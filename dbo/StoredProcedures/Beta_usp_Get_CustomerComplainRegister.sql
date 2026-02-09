  CREATE PROCEDURE [Beta_usp_Get_CustomerComplainRegister]            
-- =============================================            
 --Author  : HARESH KYADA            
 --Created On : 09/22/2017            
 -- Description : Get Single Record of dbo.CustomerComplainRegister            
 -- Parameters : Exec [Beta_usp_Get_CustomerComplainRegister] 1,49            
            
 --Updated By: Sweta Rana            
 -- Date : 4/12/2019            
 --Desc : Added DepartmentID for Select       
  --Updated By: chaitali shinde           
 -- Date : 4/12/2025            
 --Desc : Added Select  query   
-- =============================================            
-- Parameters for CustomerComplainRegister Table            
 @CompanyID TINYINT=NULL            
 ,@CustomerComplainRegisterID int =0             
AS            
BEGIN            
 BEGIN TRY            
 SET NOCOUNT ON;            
            
     SELECT CCR.CustomerComplainRegisterID,            
     CCR.ClientID,            
     CM.ClientName,             
     CCR.Complain,             
     CCR.ComplainDate,             
                    CCAD.RootCauseAnalysis,             
     CCAD.CorrectiveAction,             
                    CCAD.DateOfCorrectiveAction,             
     CCAD.PreventativeAction,             
                    CCAD.DateOfPreventativeAction,            
     CCAD.CustomerComplainActionDetailID,            
     CCSM.CustomerComplainStatusID,            
     ccsm.CustomerComplainStatusText            
    ,CCR.DepartmentID            
    ,CCR.ProbabilityType            
    ,CCR.ImpactType            
    ,CCR.RiskStatusID            
    ,RM.RoleName as DepartmentName            
    ,PM.Probability as ProbabilityText            
    ,IM.Impact as ImpactText            
    ,CAST(CCR.ValueType as varchar) as ValueType            
    ,RRSM.RiskRegisterStatusName as RiskStatusName            
   -- ,CCR.ClientGeneralDocumentID            
    --,CGD.FileName            
   FROM    dbo.ClientMaster CM WITH(NOLOCK)            
    INNER JOIN dbo.CustomerComplainRegister CCR WITH(NOLOCK)             
     ON CM.ClientID = CCR.ClientID             
            
    INNER JOIN dbo.CustomerComplainActionDetail CCAD WITH(NOLOCK)             
     ON CCR.CustomerComplainRegisterID = CCAD.CustomerComplainRegisterID             
    INNER JOIN dbo.CustomerComplainStatusMaster CCSM WITH(NOLOCK)             
     ON CCSM.CustomerComplainStatusID = CCAD.CustomerComplainStatusID            
    LEFT JOIN RoleMaster RM ON RM.RoleID=CCR.DepartmentID            
    LEFT JOIN ProbabilityMaster PM WITH(NOLOCK) ON PM.ProbabilityID=CCR.ProbabilityType            
    LEFT JOIN ImpactMaster IM WITH(NOLOCK) ON IM.ImpactID=CCR.ImpactType            
    LEFT JOIN RiskRegisterStatusMaster RRSM WITH(NOLOCK) ON CCR.RiskStatusID=RRSM.RiskRegisterStatusID            
    --LEFT JOIN ClientGeneralDocument CGD  WITH(NOLOCK)             
    -- ON CGD.ClientGeneralDocumentID = CCR.ClientGeneralDocumentID             
   Where CCR.CompanyID=@CompanyID             
    AND CCR.CustomerComplainRegisterID = @CustomerComplainRegisterID            
    AND CCR.IsActive = 1            
               
   IF @CustomerComplainRegisterID <> 0            
                 BEGIN            
                     SELECT RMT.RiskMitigationPlanTxnID,            
                            RMT.ProbabilityImpactMappingID,            
                            RMT.MitigationPlan AS MitigationPlanText,            
                            RMT.CustomerComplainRegisterID,            
                            RMT.CreatedBy,            
                            CONVERT( VARCHAR(20), RMT.CreatedDate, 101) AS MitigationPlanCreatedDate,            
                            UM.DisplayUserName AS CreatedName,            
                            PIM.RiskValue AS RiskValueAfterMitigation,            
                            PBM.Probability as ProbabilityText,            
                            IM.Impact as ImpactText,            
                            PBM.ProbabilityID as ProbabilityType,            
                            IM.ImpactID as ImpactType,            
        RSM.RiskStrategyName,            
        RMT.ActionDate AS strActionDate,          
        RMT.NextReviewDate AS strNextReviewDate,           
        RMT.ManagementNote           
                     FROM RiskMitigationPlanTxn RMT WITH (NOLOCK)            
        LEFT JOIN CustomerComplainRegister RRM WITH (NOLOCK) ON RRM.CustomerComplainRegisterID = RMT.CustomerComplainRegisterID            
                          LEFT JOIN UserMaster UM WITH (NOLOCK) ON UM.UserId = RMT.CreatedBy            
               LEFT JOIN ProbabilityImpactMapping PIM WITH (NOLOCK) ON PIM.ProbabilityImpactMappingID = RMT.ProbabilityImpactMappingID            
                          LEFT JOIN ProbabilityMaster PBM WITH (NOLOCK) ON PBM.ProbabilityID = PIM.ProbabilityID            
                          LEFT JOIN ImpactMaster IM WITH (NOLOCK) ON IM.ImpactID = PIM.ImpactID            
      LEFT JOIN RiskStrategyMaster RSM WITH (NOLOCK) ON RSM.RiskStrategyID = RMT.RiskStrategyID            
                     WHERE RMT.CustomerComplainRegisterID = @CustomerComplainRegisterID            
                     ORDER BY RMT.RiskMitigationPlanTxnID DESC;            
                 END;        
           
 SELECT      
    ClientGeneralDocumentID,      
    FileName,      
    FileExtension,      
    FileType,      
    CompanyID,      
    CustomerComplainRegisterID,      
     
 FileDocument    
FROM ClientGeneralDocument WITH (NOLOCK)      
WHERE CustomerComplainRegisterID = @CustomerComplainRegisterID      
  AND CompanyID = @CompanyID;      
 END TRY                   
    BEGIN CATCH            
    EXEC dbo.uspErrorHandling             
  END CATCH;            
END

GO

