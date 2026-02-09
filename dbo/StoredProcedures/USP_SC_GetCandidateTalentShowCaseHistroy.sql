
CREATE PROCEDURE [dbo].[USP_SC_GetCandidateTalentShowCaseHistroy]        
-- ===============================================================        
-- Author    : Vishakha Thorave       
-- Create date : 3 July 2025        
-- Description : Get All records for Talent Showcase Master      
-- Parameters  : Exec [USP_SC_GetCandidateTalentShowCaseHistroy] 1681600         
-- ================================================================   
@CandidateID int = 0  
AS        
     BEGIN        
         SET NOCOUNT ON;        
         BEGIN TRY        
		SELECT    
            Tsc.Comment,  
            Tsc.CreatedDate,  
            u.DisplayUserName,  
            (  
                SELECT STRING_AGG(rm.Reason, ', ')  
                FROM STRING_SPLIT(Tsc.TalentShowCaseReasonIDS, ',') AS split  
                INNER JOIN TalentShowCaseReasonMaster rm   
                    ON TRY_CAST(split.value AS INT) = rm.TalentShowCaseReasonMasterID  
            ) AS Reasons,  
            (  
                SELECT TOP 1 rt.ReasonTypeText   
                FROM STRING_SPLIT(Tsc.TalentShowCaseReasonIDS, ',') AS split  
                INNER JOIN TalentShowCaseReasonMaster rm   
                    ON TRY_CAST(split.value AS INT) = rm.TalentShowCaseReasonMasterID  
                INNER JOIN ReasonTypeMaster rt  
                    ON rm.ReasonTypeID = rt.ReasonTypeID  
            ) AS ReasonTypeText  
        FROM CandidateTalentShowCaseHistory Tsc   
        INNER JOIN UserMaster U 
            ON U.Userid = Tsc.CreatedBy  
        WHERE Tsc.CandidateID = @CandidateID
        ORDER BY Tsc.CreatedDate DESC;  -- Added ordering here
  
         END TRY        
         BEGIN CATCH        
             EXEC dbo.uspErrorHandling;        
         END CATCH;        
         SET NOCOUNT OFF;        
     END;

GO

