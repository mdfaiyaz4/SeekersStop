package com.faiyaz.SeekersStop.Repository;

import com.faiyaz.SeekersStop.Entity.Job;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;

import java.util.List;
import java.util.Optional;

public interface JobRepository extends JpaRepository<Job,Long>, JpaSpecificationExecutor<Job> {

    public Optional<Job> findByIdAndActiveTrue(Long id);
    public Page<Job> findByRecruiterId(Long id, Pageable pageable);
}
