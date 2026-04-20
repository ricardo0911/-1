//package com.langchain4j.ai.project.service;
//
//import dev.langchain4j.data.document.Document;
//import dev.langchain4j.data.document.loader.FileSystemDocumentLoader;
//import dev.langchain4j.data.document.parser.apache.pdfbox.ApachePdfBoxDocumentParser;
//import dev.langchain4j.data.document.splitter.DocumentSplitters;
//import dev.langchain4j.data.segment.TextSegment;
//import dev.langchain4j.model.embedding.EmbeddingModel;
//import dev.langchain4j.store.embedding.EmbeddingStore;
//import dev.langchain4j.store.embedding.EmbeddingStoreIngestor;
//import jakarta.annotation.PostConstruct;
//import org.springframework.beans.factory.annotation.Autowired;
//import org.springframework.stereotype.Service;
//
//import java.nio.file.FileSystems;
//import java.nio.file.PathMatcher;
//import java.util.ArrayList;
//import java.util.List;
//
//@Service
//public class KnowledgeBaseInitializer {
//
//    @Autowired
//    private EmbeddingStore<TextSegment> embeddingStore;
//
//    // 🌟 新增：注入你配置好的 1024 维 Embedding 模型
//    @Autowired
//    private EmbeddingModel embeddingModel;
//
//    // 将目录路径提取为常量
//    private static final String KNOWLEDGE_BASE_DIR = "E:/knowledge";
//
//    @PostConstruct
//    public void init() {
//        System.out.println("========================================");
//        System.out.println("开始扫描并加载知识库文档到 Pinecone...");
//        System.out.println("目标目录: " + KNOWLEDGE_BASE_DIR);
//        System.out.println("========================================");
//
//        try {
//            List<Document> allDocuments = new ArrayList<>();
//
//            // 1. TXT 读取
//            try {
//                PathMatcher txtMatcher = FileSystems.getDefault().getPathMatcher("glob:*.txt");
//                List<Document> txtDocuments = FileSystemDocumentLoader.loadDocuments(KNOWLEDGE_BASE_DIR, txtMatcher);
//                if (txtDocuments != null) allDocuments.addAll(txtDocuments);
//            } catch (Exception e) { System.out.println("⚠️ TXT 文件扫描异常: " + e.getMessage()); }
//
//            // 2. MD 读取
//            try {
//                PathMatcher mdMatcher = FileSystems.getDefault().getPathMatcher("glob:*.md");
//                List<Document> mdDocuments = FileSystemDocumentLoader.loadDocuments(KNOWLEDGE_BASE_DIR, mdMatcher);
//                if (mdDocuments != null) allDocuments.addAll(mdDocuments);
//            } catch (Exception e) { System.out.println("⚠️ MD 文件扫描异常: " + e.getMessage()); }
//
//            // 3. PDF 读取
//            try {
//                PathMatcher pdfMatcher = FileSystems.getDefault().getPathMatcher("glob:*.pdf");
//                List<Document> pdfDocuments = FileSystemDocumentLoader.loadDocuments(KNOWLEDGE_BASE_DIR, pdfMatcher, new ApachePdfBoxDocumentParser());
//                if (pdfDocuments != null) allDocuments.addAll(pdfDocuments);
//            } catch (Exception e) { System.out.println("⚠️ PDF 文件扫描异常: " + e.getMessage()); }
//
//            // 4. 向量化并存储
//            if (!allDocuments.isEmpty()) {
//                System.out.println("🚀 开始调用大模型进行向量化，共需处理 " + allDocuments.size() + " 个原始文档...");
//
//                // 🌟 核心修改：显式指定模型和文档切分规则
//                EmbeddingStoreIngestor ingestor = EmbeddingStoreIngestor.builder()
//                        .embeddingStore(embeddingStore)
//                        .embeddingModel(embeddingModel) // 强制使用你的 1024 维模型
//                        // 加入切分器：按 1000 个字符一段切分，段落之间重叠 100 个字符（防止上下文断裂）
//                        .documentSplitter(DocumentSplitters.recursive(1000, 100))
//                        .build();
//
//                // 执行向量化和入库操作
//                ingestor.ingest(allDocuments);
//
//                System.out.println("🎉 知识库初始化完成！已全部存入 Pinecone (1024维)。");
//                System.out.println("========================================");
//            } else {
//                System.out.println("⚠️ 未找到任何有效文档，本次没有数据入库。");
//            }
//
//        } catch (Exception e) {
//            System.err.println("❌ 知识库加载过程发生致命错误: " + e.getMessage());
//            e.printStackTrace();
//        }
//    }
//}