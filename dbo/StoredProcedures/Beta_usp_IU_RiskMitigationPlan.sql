CREATE PROCEDURE [dbo].[Beta_usp_IU_RiskMitigationPlan]    
-- =============================================    
-- Author: CHAITALI Shinde   
-- Create date : 23-Dec-2025    
-- Description : Insert or update Risk mitigation plan for individual     
    
/*Parameters : Exec [Beta_usp_IU_RiskMitigationPlan]     
*/    
    
-- =============================================    
@CustomerComplainRegisterID        INT          = 0,    
@RiskMitigationPlanTxnID INT          = 0,    
@MitigationPlan          VARCHAR(MAX) = NULL,    
@ProbabilityID           INT          = 0,    
@ImpactID                INT          = 0,    
@CreatedBy               INT          = 0,    
@RiskStrategyID          TINYINT      = 0,    
@NextReviewDate          DATETIME     = NULL,    
@ActionDate              DATETIME     = NULL,    
@ManagementNote          VARCHAR(600) = NULL,  
@CompanyID TINYINT=NULL  
AS    
     BEGIN    
         BEGIN TRY    
             SET NOCOUNT ON;    
             DECLARE @ID INT;    
             IF(@ProbabilityID = 0)    
                 BEGIN    
                     SET @ProbabilityID = NULL;    
                 END;    
             IF(@ImpactID = 0)    
                 BEGIN    
                     SET @ImpactID = NULL;    
                 END;    
             IF(NOT EXISTS    
               (    
                   SELECT 1    
                   FROM RiskMitigationPlanTxn WITH (NOLOCK)    
                   WHERE RiskMitigationPlanTxnID = @RiskMitigationPlanTxnID    
               ))    
                 BEGIN    
                     INSERT INTO [dbo].RiskMitigationPlanTxn    
                     (CustomerComplainRegisterID,    
                      ProbabilityImpactMappingID,    
                      MitigationPlan,    
                      CreatedDate,    
                      CreatedBy,    
                      RiskStrategyID,  
                      NextReviewDate,    
                      ActionDate,  
                      ManagementNote,  
       CompanyID  
                     )    
                     VALUES    
                     (@CustomerComplainRegisterID ,    
                     (    
                         SELECT TOP 1 PIM.ProbabilityImpactMappingID    
                         FROM ProbabilityImpactMapping PIM WITH (NOLOCK)    
                         WHERE PIM.ProbabilityID = @ProbabilityID    
                               AND PIM.ImpactID = @ImpactID    
                     ),    
                      @MitigationPlan,    
                      GETDATE(),    
                      @CreatedBy,    
                      @RiskStrategyID,    
                      @NextReviewDate,    
                      @ActionDate,    
                      @ManagementNote,  
       @CompanyID  
                     );    
                     SET @ID = IDENT_CURRENT('RiskMitigationPlanTxn');    
                 END;    
             ELSE    
                 BEGIN    
                     UPDATE [dbo].RiskMitigationPlanTxn    
                       SET    
                          CustomerComplainRegisterID = @CustomerComplainRegisterID ,    
                           ProbabilityImpactMappingID =    
                     (    
                         SELECT TOP 1 PIM.ProbabilityImpactMappingID    
                         FROM ProbabilityImpactMapping PIM WITH (NOLOCK)    
                         WHERE PIM.ProbabilityID = @ProbabilityID    
                               AND PIM.ImpactID = @ImpactID    
                     ),    
                           MitigationPlan = @MitigationPlan,    
                           CreatedDate = GETDATE(),    
                           CreatedBy = @CreatedBy,    
                           RiskStrategyID = @RiskStrategyID,     
                           NextReviewDate = @NextReviewDate,    
                           ActionDate = @ActionDate,   
                           ManagementNote = @ManagementNote    
                     WHERE RiskMitigationPlanTxnID = @RiskMitigationPlanTxnID;    
    SET @ID = @RiskMitigationPlanTxnID;    
                 END;    
             SELECT @ID;    
         END TRY    
         BEGIN CATCH    
             EXEC dbo.uspErrorHandling;    
         END CATCH;    
     END;

GO

