package com.merchant.onboarding.repository;

import com.merchant.onboarding.entity.Merchant;
import org.springframework.data.domain.Sort;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface MerchantRepository extends JpaRepository<Merchant, Long> {

    List<Merchant> findByApplicationStatus(String applicationStatus, Sort sort);
}
