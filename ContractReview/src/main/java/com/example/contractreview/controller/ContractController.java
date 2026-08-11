package com.example.contractreview.controller;

import com.example.contractreview.common.Result;
import com.example.contractreview.model.vo.ContractPreviewVO;
import com.example.contractreview.model.vo.ContractStatsVO;
import com.example.contractreview.model.vo.ContractVO;
import com.example.contractreview.model.vo.ContractVOPackage.UploadResultVO;
import com.example.contractreview.service.ContractService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import javax.servlet.http.HttpServletRequest;
import javax.validation.constraints.NotNull;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.core.io.Resource;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;

@RestController
@RequestMapping("/contract")
@Slf4j
@RequiredArgsConstructor
@Tag(name = "合同接口")
public class ContractController {

    private final ContractService contractService;

    // 上传合同
    @PostMapping("/upload")
    @Operation(summary = "上传合同")
    public Result<UploadResultVO> uploadContract(@RequestParam @NotNull(message = "文件不能为空") MultipartFile file) {
        return contractService.uploadContract(file);
    }

    // 批量上传合同
    @PostMapping("/batch-upload")
    @Operation(summary = "批量上传合同")
    public Result<List<UploadResultVO>> batchUploadContracts(@RequestParam @NotNull(message = "文件不能为空") List<MultipartFile> files) {
        return contractService.batchUploadContracts(files);
    }

    // 获取合同列表
    @GetMapping("/list")
    @Operation(summary = "获取合同列表")
    public Result<List<ContractVO>> getContractList(@RequestParam(required = false, defaultValue = "1") Integer page,
                                                    @RequestParam(required = false, defaultValue = "10") Integer pageSize,
                                                    @RequestParam(required = false) String keyword) {
        return contractService.getContractList(page, pageSize, keyword);
    }

    // 删除合同
    @DeleteMapping("/{id}")
    @Operation(summary = "删除合同")
    public Result<String> deleteContract(@PathVariable("id") Long id) {
        return contractService.deleteContract(id);
    }

    // 批量删除合同
    @DeleteMapping("/batch")
    @Operation(summary = "批量删除合同")
    public Result<String> batchDeleteContracts(@RequestParam List<Long> ids) {
        return contractService.batchDeleteContracts(ids);
    }

    // 获取合同统计数据
    @GetMapping("/stats")
    @Operation(summary = "获取合同统计数据")
    public Result<ContractStatsVO> getContractStats() {
        return contractService.getContractStats();
    }

    // 获取合同预览信息
    @GetMapping("/preview/{contractId}")
    @Operation(summary = "获取合同预览信息")
    public Result<ContractPreviewVO> getContractPreview(@PathVariable("contractId") Long contractId) {
        return contractService.getContractPreview(contractId);
    }

    // 获取合同文件（用于预览）
    @GetMapping("/file/{contractId}")
    @Operation(summary = "获取合同文件")
    public ResponseEntity<Resource> getContractFile(@PathVariable("contractId") Long contractId,
                                                    HttpServletRequest request) {
        return contractService.getContractFile(contractId, request);
    }

    // 下载合同文件
    @GetMapping("/download/{contractId}")
    @Operation(summary = "下载合同文件")
    public ResponseEntity<Resource> downloadContractFile(@PathVariable("contractId") Long contractId,
                                                         HttpServletRequest request) {
        return contractService.downloadContractFile(contractId, request);
    }

}
