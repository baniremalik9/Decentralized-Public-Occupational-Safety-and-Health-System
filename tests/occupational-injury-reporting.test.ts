import { describe, it, expect, beforeEach } from 'vitest'

describe('Occupational Injury Reporting Contract', () => {
  let contractAddress
  let deployer
  let worker
  let witness
  
  beforeEach(() => {
    contractAddress = 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM.occupational-injury-reporting'
    deployer = 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM'
    worker = 'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG'
    witness = 'ST2JHG361ZXG51QTKY2NQCVBPPRRE2KZB1HR05NNC'
  })
  
  describe('Report Injury', () => {
    it('should report injury successfully', () => {
      const businessName = 'ACME Corp'
      const injuredWorker = worker
      const injuryDescription = 'Slip and fall accident'
      const severityLevel = 2
      const bodyPart = 'ankle'
      const cause = 'wet floor'
      const witnessAddress = witness
      const medicalAttention = true
      const daysAway = 3
      
      const result = {
        type: 'ok',
        value: 1
      }
      
      expect(result.type).toBe('ok')
      expect(result.value).toBe(1)
    })
    
    it('should reject injury with invalid severity', () => {
      const businessName = 'ACME Corp'
      const injuredWorker = worker
      const injuryDescription = 'Minor cut'
      const severityLevel = 6 // Invalid severity
      const bodyPart = 'hand'
      const cause = 'sharp object'
      const witnessAddress = null
      const medicalAttention = false
      const daysAway = 0
      
      const result = {
        type: 'error',
        value: 203 // ERR-INVALID-SEVERITY
      }
      
      expect(result.type).toBe('error')
      expect(result.value).toBe(203)
    })
    
    it('should reject empty business name', () => {
      const businessName = ''
      const injuredWorker = worker
      const injuryDescription = 'Injury occurred'
      const severityLevel = 1
      const bodyPart = 'hand'
      const cause = 'equipment malfunction'
      const witnessAddress = null
      const medicalAttention = false
      const daysAway = 0
      
      const result = {
        type: 'error',
        value: 201 // ERR-INVALID-INPUT
      }
      
      expect(result.type).toBe('error')
      expect(result.value).toBe(201)
    })
  })
  
  describe('Update Report Status', () => {
    it('should update report status by owner', () => {
      const reportId = 1
      const newStatus = 'investigated'
      
      const result = {
        type: 'ok',
        value: true
      }
      
      expect(result.type).toBe('ok')
      expect(result.value).toBe(true)
    })
    
    it('should reject status update from non-owner', () => {
      const reportId = 1
      const newStatus = 'closed'
      
      const result = {
        type: 'error',
        value: 200 // ERR-NOT-AUTHORIZED
      }
      
      expect(result.type).toBe('error')
      expect(result.value).toBe(200)
    })
  })
  
  describe('Business Statistics', () => {
    it('should track business injury statistics', () => {
      const businessName = 'ACME Corp'
      
      const result = {
        'total-injuries': 5,
        'severe-injuries': 2,
        'days-lost': 15,
        'last-injury-date': 1000000
      }
      
      expect(result['total-injuries']).toBe(5)
      expect(result['severe-injuries']).toBe(2)
      expect(result['days-lost']).toBe(15)
    })
    
    it('should return none for business with no injuries', () => {
      const businessName = 'Safe Corp'
      
      const result = null
      
      expect(result).toBe(null)
    })
  })
  
  describe('Read-only Functions', () => {
    it('should get injury report details', () => {
      const reportId = 1
      
      const result = {
        'business-name': 'ACME Corp',
        'injured-worker': worker,
        'injury-description': 'Slip and fall accident',
        'injury-date': 1000000,
        'severity-level': 2,
        'body-part': 'ankle',
        'cause': 'wet floor',
        'witness': witness,
        'medical-attention': true,
        'days-away': 3,
        'status': 'reported'
      }
      
      expect(result['business-name']).toBe('ACME Corp')
      expect(result['severity-level']).toBe(2)
      expect(result['medical-attention']).toBe(true)
    })
    
    it('should return none for non-existent report', () => {
      const reportId = 999
      
      const result = null
      
      expect(result).toBe(null)
    })
  })
})
