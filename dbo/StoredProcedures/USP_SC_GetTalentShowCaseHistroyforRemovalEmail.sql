CREATE PROCEDURE [dbo].[USP_SC_GetTalentShowCaseHistroyforRemovalEmail]            
-- ===============================================================            
-- Author    : Vishakha Thorave           
-- Create date : 8 July 2025            
-- Description : Get TalentShowCase Histroy to send Removal Email to Recruiter       
-- Parameters  : Exec [USP_SC_GetTalentShowCaseHistroyforRemovalEmail] 2789755, 27           
-- ================================================================       
@CandidateID int = 0,    
@CandidateTalentShowCaseHistoryID int = 0    
AS            
     BEGIN            
         SET NOCOUNT ON;            
         BEGIN TRY     
    
   Declare @MovedtoTalentshowcaseRecruiterName VARCHAR(100),    
   @MovedtoTalentshowcaseRecruiterEmail VARCHAR(255);    
    
   SELECT TOP 1     
    @MovedtoTalentshowcaseRecruiterName = U.DisplayUserName,     
    @MovedtoTalentshowcaseRecruiterEmail =  U.UserEmail     
   FROM CandidateTalentShowCaseHistory CTH    
   INNER JOIN       
   UserMaster U with (nolock) ON U.Userid = CTH.CreatedBy      
   WHERE CTH.CandidateID = @CandidateID    
    AND EXISTS (    
   SELECT 1    
   FROM STRING_SPLIT(CTH.TalentShowCaseReasonIDS, ',') AS split    
   INNER JOIN TalentShowCaseReasonMaster rm    
    ON TRY_CAST(split.value AS INT) = rm.TalentShowCaseReasonMasterID    
   INNER JOIN ReasonTypeMaster rt    
    ON rm.ReasonTypeID = rt.ReasonTypeID    
   WHERE rt.ReasonTypeID = 1     
  ) order by 1 desc    
    
  SELECT  TOP 1        
    Tsc.CreatedDate,
	u.DisplayUserName,
 Cm.FirstName+' '+Cm.LastName CandidateName,    
 @MovedtoTalentshowcaseRecruiterName MovedtoTalentshowcaseRecruiterName,     
 @MovedtoTalentshowcaseRecruiterEmail MovedtoTalentshowcaseRecruiterEmail,    
    (      
        SELECT STRING_AGG(rm.Reason, ', ')      
        FROM STRING_SPLIT(Tsc.TalentShowCaseReasonIDS, ',') AS split      
        INNER JOIN TalentShowCaseReasonMaster rm  with (nolock)      
            ON TRY_CAST(split.value AS INT) = rm.TalentShowCaseReasonMasterID      
    ) AS Reasons      
        
FROM       
    CandidateTalentShowCaseHistory Tsc     
 INNER JOIN       
    CandidateMaster CM with (nolock) ON CM.CandidateID = Tsc.CandidateID      
 INNER JOIN       
  UserMaster U with (nolock) ON U.Userid = Tsc.CreatedBy      
 WHERE       
  Tsc.CandidateID = @CandidateID     
  order by 1 desc;      
      
         END TRY            
         BEGIN CATCH            
             EXEC dbo.uspErrorHandling;            
         END CATCH;            
         SET NOCOUNT OFF;            
     END;

GO

