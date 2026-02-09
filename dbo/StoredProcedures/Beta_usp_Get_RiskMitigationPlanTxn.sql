  CREATE PROCEDURE [dbo].[Beta_usp_Get_RiskMitigationPlanTxn]          
-- =============================================          
-- Author: chaitali shinde         
-- Create date :23-Dec-2025         
-- Description : Mitigation Plan for individual by RiskRegisterID          
-- Parameters : Exec [Beta_usp_Get_RiskMitigationPlanTxn] 99,0          
-- =============================================          
@CustomerComplainRegisterID       INT = 0,          
@RiskMitigationPlanTxnID INT = 0 ,      
@CompanyID INT = 0       
AS          
     BEGIN          
         BEGIN TRY          
             SET NOCOUNT ON;          
             IF(@RiskMitigationPlanTxnID = 0)          
                 BEGIN          
                     SELECT TOP (1) @RiskMitigationPlanTxnID = ISNULL(RiskMitigationPlanTxnID, 0)          
                     FROM RiskMitigationPlanTxn WITH(NOLOCK)          
                     WHERE CustomerComplainRegisterID = @CustomerComplainRegisterID          
                     ORDER BY CreatedDate DESC;          
                 END;          
          
             IF @CustomerComplainRegisterID <> 0          
                AND @RiskMitigationPlanTxnID <> 0          
                 BEGIN          
                     SELECT RMT.RiskMitigationPlanTxnID,          
                            RMT.ProbabilityImpactMappingID,          
                            RMT.MitigationPlan AS MitigationPlanText,          
                            RMT.CustomerComplainRegisterID,          
                            RMT.CreatedBy,          
                            RMT.CreatedDate,          
                UM.DisplayUserName AS CreatedName,          
                            PIM.RiskValue AS RiskValueAfterMitigation,          
                            PBM.Probability as ProbabilityText,          
                            IM.Impact as ImpactText,          
                            PBM.ProbabilityID as ProbabilityType,          
                            IM.ImpactID as ImpactType,          
                            RMT.RiskStrategyID,         
                            RMT.NextReviewDate,          
                            RMT.ActionDate,        
                            RMT.ManagementNote,          
                            RRM.Complain          
                     FROM RiskMitigationPlanTxn RMT WITH (NOLOCK)          
                          LEFT JOIN CustomerComplainRegister RRM WITH (NOLOCK) ON RRM.CustomerComplainRegisterID = RMT.CustomerComplainRegisterID          
                          LEFT JOIN UserMaster UM WITH (NOLOCK) ON UM.UserId = RMT.CreatedBy          
                          LEFT JOIN ProbabilityImpactMapping PIM WITH (NOLOCK) ON PIM.ProbabilityImpactMappingID = RMT.ProbabilityImpactMappingID          
                          LEFT JOIN ProbabilityMaster PBM WITH (NOLOCK) ON PBM.ProbabilityID = PIM.ProbabilityID          
                          LEFT JOIN ImpactMaster IM WITH (NOLOCK) ON IM.ImpactID = PIM.ImpactID          
                     WHERE RMT.CustomerComplainRegisterID = @CustomerComplainRegisterID          
                           AND RMT.RiskMitigationPlanTxnID = @RiskMitigationPlanTxnID;          
                     IF @CustomerComplainRegisterID <> 0          
                         BEGIN          
                             SELECT RMT.RiskMitigationPlanTxnID,          
                                    RMT.ProbabilityImpactMappingID,          
                                    RMT.MitigationPlan AS MitigationPlanText,          
                                    RMT.CustomerComplainRegisterID,          
                                    RMT.CreatedBy,          
                                    RMT.CreatedDate AS MitigationPlanCreatedDate,          
                                    UM.DisplayUserName AS CreatedName,         
                                    PIM.RiskValue AS RiskValueAfterMitigation,          
                                    PBM.Probability as ProbabilityText,          
                                    IM.Impact as ImpactText,          
              PBM.ProbabilityID as ProbabilityType,          
                                    IM.ImpactID as ImpactType,          
                                    RMT.RiskStrategyID,          
                                    RMT.NextReviewDate AS strNextReviewDate,          
                                    RMT.ActionDate AS strActionDate,         
              RMT.ManagementNote,           
        RSM.RiskStrategyName,          
        RRM.Complain           
                             FROM RiskMitigationPlanTxn RMT WITH (NOLOCK)          
                                  LEFT JOIN CustomerComplainRegister RRM WITH (NOLOCK) ON RRM.CustomerComplainRegisterID = RMT.CustomerComplainRegisterID          
                                  LEFT JOIN UserMaster UM WITH (NOLOCK) ON UM.UserId = RMT.CreatedBy          
                                  LEFT JOIN ProbabilityImpactMapping PIM WITH (NOLOCK) ON PIM.ProbabilityImpactMappingID = RMT.ProbabilityImpactMappingID          
                                  LEFT JOIN ProbabilityMaster PBM WITH (NOLOCK) ON PBM.ProbabilityID = PIM.ProbabilityID          
                                  LEFT JOIN ImpactMaster IM WITH (NOLOCK) ON IM.ImpactID = PIM.ImpactID          
                                  LEFT JOIN RiskStrategyMaster RSM WITH (NOLOCK) ON RSM.RiskStrategyID = RMT.RiskStrategyID          
                             WHERE RMT.CustomerComplainRegisterID = @CustomerComplainRegisterID         
                             ORDER BY RMT.CreatedDate DESC;          
                         END;          
                 END;          
               
    ELSE          
            
    BEGIN          
     SELECT  RRM.Complain           
                FROM CustomerComplainRegister RRM  WITH (NOLOCK)          
                WHERE RRM.CustomerComplainRegisterID = @CustomerComplainRegisterID        
    END;          
         END TRY          
         BEGIN CATCH          
             EXEC dbo.uspErrorHandling;          
         END CATCH;          
     END;

GO

