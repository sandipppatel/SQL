CREATE PROCEDURE [dbo].[USP_SC_GetDetailstoSendConnectEmailtoCandidate]          
-- ===============================================================          
-- Author    : Vishakha Thorave         
-- Create date : 11 July 2025          
-- Description : Get TalentShowCase Histroy to send Removal Email to Recruiter     
-- Parameters  : Exec [USP_SC_GetDetailstoSendConnectEmailtoCandidate] 2789687        
-- ================================================================     
@CandidateID int = 0 
AS          
     BEGIN          
         SET NOCOUNT ON;          
         BEGIN TRY   
  
	SELECT TOP 1  
	    U.UserID,
		U.DisplayUserName,   
		U.UserEmail RecruiterEmail,
		U.WorkPhone RecruiterPhone,
		Cm.FirstName+' '+Cm.LastName CandidateName,
		Cm.Email CandidateEmail
   FROM CandidateTalentShowCaseHistory CTH  
    INNER JOIN     
    CandidateMaster CM with (nolock) ON CM.CandidateID = CM.CandidateID  
   INNER JOIN     
   UserMaster U with (nolock) ON U.Userid = CTH.CreatedBy    
   WHERE CTH.CandidateID = 2789687  
    AND EXISTS (  
   SELECT 1  
   FROM STRING_SPLIT(CTH.TalentShowCaseReasonIDS, ',') AS split  
   INNER JOIN TalentShowCaseReasonMaster rm  
    ON TRY_CAST(split.value AS INT) = rm.TalentShowCaseReasonMasterID  
   INNER JOIN ReasonTypeMaster rt  
    ON rm.ReasonTypeID = rt.ReasonTypeID  
   WHERE rt.ReasonTypeID = 1   
  ) order by 1 desc  
  
   
    
	END TRY          
	BEGIN CATCH          
		EXEC dbo.uspErrorHandling;          
	END CATCH;          
	SET NOCOUNT OFF;          
END;

GO

