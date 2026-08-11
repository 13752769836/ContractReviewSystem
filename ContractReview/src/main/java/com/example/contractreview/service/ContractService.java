package com.example.contractreview.service;

import com.example.contractreview.common.Result;
import com.example.contractreview.model.vo.ContractPreviewVO;
import com.example.contractreview.model.vo.ContractStatsVO;
import com.example.contractreview.model.vo.ContractVOPackage.UploadResultVO;
import com.example.contractreview.model.vo.ContractVO;
import javax.servlet.http.HttpServletRequest;
import javax.validation.constraints.NotNull;
import org.springframework.core.io.Resource;
import org.springframework.http.ResponseEntity;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;

public interface ContractService {

    // 上传合同
    Result<UploadResultVO> uploadContract(@NotNull(message = "文件不能为空") MultipartFile file);

    // 批量上传合同
    Result<List<UploadResultVO>> batchUploadContracts(List<MultipartFile> files);

    // 获取合同列表
    Result<List<ContractVO>> getContractList(Integer page, Integer pageSize, String keyword);

    // 删除合同
    Result<String> deleteContract(Long contractId);

    // 批量删除合同
    Result<String> batchDeleteContracts(List<Long> contractIds);

    // 获取合同统计数据
    Result<ContractStatsVO> getContractStats();

    // 获取合同预览信息
    Result<ContractPreviewVO> getContractPreview(Long contractId);

    // 获取合同文件（用于预览）
    ResponseEntity<Resource> getContractFile(Long contractId, HttpServletRequest request);

    // 下载合同文件
    ResponseEntity<Resource> downloadContractFile(Long contractId, HttpServletRequest request);
}
