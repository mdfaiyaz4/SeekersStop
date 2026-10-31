package com.faiyaz.SeekersStop.Service;

import com.faiyaz.SeekersStop.UserDefinedExceptions.IllegalStateException;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.UUID;

@Service
public class FileStorageService {

    private final Path uploadPath = Paths.get("uploads/cv");

    public String storeCv(MultipartFile file) {

        validateCv(file);

        try {
            Files.createDirectories(uploadPath);

            String fileName = UUID.randomUUID() + ".pdf";

            Path filePath = uploadPath.resolve(fileName);

            Files.copy(file.getInputStream(), filePath);

            return filePath.toString();

        } catch (IOException e) {
            throw new IllegalStateException("Failed to store CV");
        }
    }

    public void deleteCv(String cvPath) {

        if (cvPath == null || cvPath.isBlank()) {
            return;
        }

        try {
            Path path = Paths.get(cvPath);

            Files.deleteIfExists(path);

        } catch (IOException e) {
            throw new IllegalStateException("Failed to delete old CV");
        }
    }

    private void validateCv(MultipartFile file) {

        if (file == null || file.isEmpty()) {
            throw new IllegalStateException("CV file is required");
        }

        String fileName = file.getOriginalFilename();

        if (fileName == null ||
                !fileName.toLowerCase().endsWith(".pdf")) {

            throw new IllegalStateException(
                    "Only PDF files are allowed"
            );
        }

        String contentType = file.getContentType();

        if (contentType == null ||
                !contentType.equalsIgnoreCase("application/pdf")) {

            throw new IllegalStateException(
                    "Only PDF files are allowed"
            );
        }

        long maxSize = 5 * 1024 * 1024;

        if (file.getSize() > maxSize) {

            throw new IllegalStateException(
                    "CV size must not exceed 5 MB"
            );
        }
    }
}