import assert from "node:assert/strict";
import {test} from "node:test";
import worker from "../src/index.js";

const origin = "https://hello-404-hello.github.io";
const folder = "第一轮作业题";

function zipNames(buffer) {
  const end = buffer.length - 22;
  assert.equal(buffer.readUInt32LE(end), 0x06054b50, "ZIP end record");
  const count = buffer.readUInt16LE(end + 10);
  let offset = buffer.readUInt32LE(end + 16);
  const files = [];
  for (let index = 0; index < count; index++) {
    assert.equal(buffer.readUInt32LE(offset), 0x02014b50, "ZIP central directory entry");
    const nameLength = buffer.readUInt16LE(offset + 28);
    const extraLength = buffer.readUInt16LE(offset + 30);
    const commentLength = buffer.readUInt16LE(offset + 32);
    const name = buffer.subarray(offset + 46, offset + 46 + nameLength).toString("utf8");
    const flags = buffer.readUInt16LE(offset + 8);
    const method = buffer.readUInt16LE(offset + 10);
    const localOffset = buffer.readUInt32LE(offset + 42);
    const localNameLength = buffer.readUInt16LE(localOffset + 26);
    const localExtraLength = buffer.readUInt16LE(localOffset + 28);
    const size = buffer.readUInt32LE(offset + 24);
    const bodyStart = localOffset + 30 + localNameLength + localExtraLength;
    const payload = buffer.subarray(bodyStart, bodyStart + size);
    assert.equal(flags & 0x0800,0x0800,"UTF-8 filenames");
    assert.equal(method,0,"stored ZIP entries");
    assert.equal(buffer.readUInt32LE(offset + 16),crc32(payload),"ZIP entry CRC");
    files.push({name,payload});
    offset += 46 + nameLength + extraLength + commentLength;
  }
  return files;
}

function crc32(bytes) {
  let value = 0xffffffff;
  for (const byte of bytes) {
    value ^= byte;
    for (let bit = 0; bit < 8; bit++) value = value & 1 ? 0xedb88320 ^ (value >>> 1) : value >>> 1;
  }
  return (value ^ 0xffffffff) >>> 0;
}

test("GET lists live variants with missing counter rows at zero; POST builds a randomized package and records selected versions", async () => {
  let countDocument = "# 解法下载次数\n\n| 解法文件 | 下载次数 |\n|---|---:|\n";
  let currentSha = "counts-sha-1";
  const scripts = [];
  for (let question = 1; question <= 22; question++) {
    const version = question === 3 ? 2 : 1;
    const name = `Q${question}_${version}.m`;
    scripts.push({name,type:"file",download_url:`https://raw.test/${name}`});
  }
  const imageBytes = Buffer.from([0xff,0xd8,0xff,0x00,0x11]);
  const supportFiles = new Map([
    ["餐盘.jpg",{rawName:"tray.jpg",bytes:imageBytes}],
    ["A1.png",{rawName:"A1.png",bytes:imageBytes}],
    ["A2.png",{rawName:"A2.png",bytes:imageBytes}],
    ["碱基对.txt",{rawName:"bases.txt",bytes:Buffer.from("上链\nACGT\n下链\nTGCA\n","utf8")}],
    ["手机号.xlsx",{rawName:"phones.xlsx",bytes:Buffer.from([0x50,0x4b,0x03,0x04,0x00,0x01])}]
  ]);
  const originalFetch = globalThis.fetch;
  globalThis.fetch = async (input, init = {}) => {
    const url = new URL(input instanceof Request ? input.url : input);
    if (url.hostname === "raw.test") {
      const asset = [...supportFiles.values()].find(file => `/${file.rawName}` === url.pathname);
      if (asset) return new Response(asset.bytes);
      const source = url.pathname.slice(1);
      return new Response(`disp('${source}')\n`, {status:200});
    }
    if (url.hostname !== "api.github.com") return new Response("not found", {status:404});
    const marker = "/contents/";
    const path = decodeURIComponent(url.pathname.slice(url.pathname.indexOf(marker) + marker.length));
    if (init.method === "PUT" && path === "web/download-counts.md") {
      const body = JSON.parse(init.body);
      countDocument = Buffer.from(body.content,"base64").toString("utf8");
      currentSha = "counts-sha-updated";
      return Response.json({content:{sha:currentSha}}, {status:200});
    }
    if (path === folder && (!init.method || init.method === "GET")) return Response.json(scripts);
    if (path.startsWith(`${folder}/`) && (!init.method || init.method === "GET")) {
      const file = supportFiles.get(path.slice(folder.length + 1));
      if (file) return Response.json({download_url:`https://raw.test/${file.rawName}`});
    }
    if (path === "web/download-counts.md" && (!init.method || init.method === "GET")) {
      return Response.json({content:Buffer.from(countDocument).toString("base64"),sha:currentSha});
    }
    return new Response(JSON.stringify({path,method:init.method}), {status:404});
  };

  const env = {GITHUB_OWNER:"Hello-404-Hello",GITHUB_REPO:"matlab",GITHUB_BRANCH:"main",GITHUB_TOKEN:"test-token",SITE_ORIGIN:origin};
  try {
    const countsResponse = await worker.fetch(new Request("https://worker.test/counts", {headers:{Origin:origin}}), env);
    assert.equal(countsResponse.status,200,await countsResponse.clone().text());
    const counts = await countsResponse.json();
    assert.equal(counts.questions.length,22);
    assert.equal(counts.questions[2].variants[0].file,"Q3_2.m");
    assert.equal(counts.questions[2].variants[0].downloadCount,0);

    const downloadResponse = await worker.fetch(new Request("https://worker.test/download", {method:"POST",headers:{Origin:origin,"Content-Type":"application/json"},body:"{}"}), env);
    assert.equal(downloadResponse.status,200);
    assert.match(downloadResponse.headers.get("Content-Type"),/application\/zip/);
    const files = zipNames(Buffer.from(await downloadResponse.arrayBuffer()));
    assert.equal(files.length,27);
    for (let question = 1; question <= 22; question++) assert.ok(files.some(file => file.name === `${folder}/Q${question}.m`));
    for (const [name,file] of supportFiles) {
      assert.ok(files.some(entry => entry.name === `${folder}/${name}`));
      assert.deepEqual(files.find(entry => entry.name === `${folder}/${name}`).payload,file.bytes);
    }
    assert.match(files.find(file => file.name === `${folder}/Q3.m`).payload.toString("utf8"),/Q3_2\.m/);
    assert.match(countDocument,/\| Q3_2\.m \| 1 \|/);
    assert.equal((countDocument.match(/^\|\s*Q\d+_\d+\.m\s*\|\s*1\s*\|$/gm) || []).length,22);

    const selected = Array.from({length:22},(_,index) => `Q${index+1}_${index===2 ? 2 : 1}.m`);
    const recordResponse = await worker.fetch(new Request("https://worker.test/record", {method:"POST",headers:{Origin:origin,"Content-Type":"application/json"},body:JSON.stringify({files:selected})}), env);
    assert.equal(recordResponse.status,200,await recordResponse.clone().text());
    assert.match(countDocument,/\| Q3_2\.m \| 2 \|/);
    const invalidRecord = await worker.fetch(new Request("https://worker.test/record", {method:"POST",headers:{Origin:origin,"Content-Type":"application/json"},body:JSON.stringify({files:[]})}), env);
    assert.equal(invalidRecord.status,400);
  } finally {
    globalThis.fetch = originalFetch;
  }
});

test("round two accepts only its designated app extensions and packages the canonical app bytes", async () => {
  const roundFolder = "第二轮作业题";
  const docs = new Map([["web/download-counts.md","unchanged"],["web/download-counts-round2.md",""]]);
  const appNumbers = new Set([5,17,22]);
  const assets = ["ps.jpg","pt.xlsx","Roster.xlsx","Temp2.xlsx","pt0.mat","排课课程数据.xlsx"];
  const names = Array.from({length:22},(_,index) => {
    const n = index+1;
    return `Q${n}_1.${appNumbers.has(n)?"mlapp":"m"}`;
  });
  const listing = [...names,"Q5_1.m","Q17_1.m","Q1_1.mlapp"].map(name => ({
    name,type:"file",download_url:`https://raw.test/incorrect-if-app/${name}`
  }));
  const originalFetch = globalThis.fetch;
  globalThis.fetch = async (input, init = {}) => {
    const url = new URL(input);
    if (url.hostname === "raw.test") return new Response(url.pathname);
    const path = decodeURIComponent(url.pathname.split("/contents/")[1]);
    if (path === roundFolder) return Response.json(listing);
    if (docs.has(path)) {
      if (init.method === "PUT") {
        docs.set(path,Buffer.from(JSON.parse(init.body).content,"base64").toString("utf8"));
        return Response.json({});
      }
      return Response.json({content:Buffer.from(docs.get(path)).toString("base64"),sha:"s"});
    }
    for (const number of appNumbers) {
      if (path === `${roundFolder}/打包应用/Q${number}_1/Q${number}.mlapp`) {
        return Response.json({download_url:`https://raw.test/canonical/Q${number}.mlapp`});
      }
    }
    for (const name of assets) {
      if (path === `${roundFolder}/${name}`) {
        return Response.json({download_url:`https://raw.test/attachments/${name}`});
      }
    }
    return new Response("not found", {status:404});
  };
  const env = {GITHUB_OWNER:"owner",GITHUB_REPO:"repo",GITHUB_TOKEN:"test-token",SITE_ORIGIN:origin};
  const request = (route, method = "GET", body) => new Request(`https://worker.test/round2/${route}`, {
    method,body:body&&JSON.stringify(body),headers:{Origin:origin}
  });
  try {
    const response = await worker.fetch(request("counts"),env);
    assert.equal(response.status,200);
    const {questions} = await response.json();
    assert.deepEqual(questions.flatMap(q => q.variants.map(v => v.file)),names);

    const bad = names.map(name => name === "Q5_1.mlapp" ? "Q5_1.m" : name);
    assert.equal((await worker.fetch(request("record","POST",{files:bad}),env)).status,400);
    const zip = await worker.fetch(request("download","POST"),env);
    assert.equal(zip.status,200);
    const entries = zipNames(Buffer.from(await zip.arrayBuffer()));
    assert.equal(entries.length,28);
    for (const number of appNumbers) {
      const name = `Q${number}.mlapp`;
      assert.equal(entries.find(e => e.name === `${roundFolder}/${name}`).payload.toString(),`/canonical/${name}`);
      assert.ok(!entries.some(e => e.name === `${roundFolder}/Q${number}.m`));
    }
    for (const name of assets) assert.ok(entries.some(e => e.name === `${roundFolder}/${name}`));
    assert.equal(docs.get("web/download-counts.md"),"unchanged");
    assert.match(docs.get("web/download-counts-round2.md"),/\| Q5_1\.mlapp \| 1 \|/);
  } finally {
    globalThis.fetch = originalFetch;
  }
});
