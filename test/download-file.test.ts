import { describe, test, before } from "node:test"
import assert from "node:assert/strict"
import {
  downloadFile,
  registerDownloadFileTransport,
} from "../src/piers/download-file"
import { state } from "../src/piers/state"

before(() => {
  state.config = {
    generic: { httpLocation: "http://example.test/files" },
  }
})

describe("downloadFile failure paths", () => {
  test("unknown transport: remote ref only, no fake local path", async () => {
    const fileId = "AgACAgQAAx0CPeEIXwABCTen-not-a-path"
    const [remote, local] = await downloadFile({
      messenger: "telegram_1",
      type: "no-such-transport",
      fileId,
    })
    assert.equal(remote, fileId)
    assert.equal(local, undefined)
  })

  test("transport err: remote ref only, no fake local path", async () => {
    registerDownloadFileTransport("test-fail", async () => ({
      err: new Error("download failed"),
      rem_fullname: "",
      local_fullname: undefined,
    }))
    const fileId = "AgACAgQAAx0C-fail-case"
    const [remote, local] = await downloadFile({
      messenger: "telegram_1",
      type: "test-fail",
      fileId,
    })
    assert.equal(remote, fileId)
    assert.equal(local, undefined)
  })

  test("empty local_fullname: remote ref only, no fake local path", async () => {
    registerDownloadFileTransport("test-empty-local", async () => ({
      rem_fullname: "",
      local_fullname: "",
    }))
    const fileId = "AgACAgQAAx0C-empty-local"
    const [remote, local] = await downloadFile({
      messenger: "telegram_1",
      type: "test-empty-local",
      fileId,
    })
    assert.equal(remote, fileId)
    assert.equal(local, undefined)
  })

  test("prefers remote_path as the display ref when provided", async () => {
    const [remote, local] = await downloadFile({
      messenger: "telegram_1",
      type: "no-such-transport",
      fileId: "ignored-id",
      remote_path: "https://cdn.example/pic.jpg",
    })
    assert.equal(remote, "https://cdn.example/pic.jpg")
    assert.equal(local, undefined)
  })
})
