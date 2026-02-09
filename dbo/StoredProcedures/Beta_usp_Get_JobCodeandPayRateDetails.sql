CREATE PROCEDURE [Beta_usp_Get_JobCodeandPayRateDetails]  
------------------------------------------------------------------------------------------------------  
-- Description : Get Details of Candidate.    
--Exec [Beta_usp_Get_JobCodeandPayRateDetails] 1313814  
------------------------------------------------------------------------------------------------------  
--SrNo. UpdatedDate           UpdatedBy            Description    
--1.    16-JULY-2024        Srishti Gaur           CAB ID 10615   
------------------------------------------------------------------------------------------------------  
    @CandidateID VARCHAR(MAX)    
AS  
BEGIN  
    BEGIN TRY  
        SET NOCOUNT ON;  
        BEGIN  
           SELECT                
    CONCAT(cm.FirstName, ' ', ISNULL(cm.MiddleName + ' ', ''), cm.LastName) AS CandidateName,  
                rm.RequirementCode,   
    CONCAT(cmr.CurrencySymbol, '', rr.PayRateToCandidate) AS PayRateToCandidates,  
    prtm.DisplayPayRateTypeText as PayRateText  
            FROM selection s WITH (NOLOCK)  
            INNER JOIN MultipleSelection ms WITH (NOLOCK) ON ms.SelectionID = s.SelectionID  
			INNER JOIN SingleSelection ss WITH (NOLOCK) ON ss.SelectionID = s.CandidateID   
            INNER JOIN RequirementMaster rm WITH (NOLOCK) ON rm.RequirementID = s.RequirementID  
            INNER JOIN RequirementRate rr WITH (NOLOCK) ON rr.RequirementID = rm.RequirementID  
            INNER JOIN CandidateMaster cm WITH (NOLOCK) ON cm.CandidateID = s.CandidateID  
			INNER JOIN PayRateTypeMaster prtm WITH (NOLOCK) ON prtm.PayRateTypeID = rr.PayRateTypeID  
			INNER JOIN CurrencyMaster cmr WITH (NOLOCK) ON cmr.CountryID = rm.CountryID  
            WHERE   
               s.CandidateID IN (SELECT DATA FROM DBO.split(@CandidateID,','))   
      and ms.ActionTaken =2   
               AND ms.ActionTakenDate >= DATEADD(MONTH,-1, Getdate())  
               AND CAST(ms.ActionTakenDate as date)  <= GETDATE()              
            ORDER BY ms.ActionTakenDate DESC
			Option (Maxrecursion 0 );  
        END         
        SET NOCOUNT OFF;  
    END TRY    
    BEGIN CATCH  
        EXEC uspErrorHandling;  
    END CATCH;  
END;

GO

