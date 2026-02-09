  
CREATE PROCEDURE [Beta_usp_GetAll_Candidate_Reference]   
--====================================================  
 --Author  :Haresh Kyada  
 --Created ON. :27/11/2017  
 --Description :References for individual candidate  
 --Parameter  :exec [usp_GetAll_Candidate_Reference] @CandidateID=97      
--====================================================  
@CompanyID TINYINT=0  
,@CandidateID INT = 0   
AS  
  
BEGIN  
  BEGIN TRY  
    SET NOCOUNT ON  
  --SET -1 FROM ACKNOLODGE CANDIDATE UPDATE REFERENCE BASED ON REQUEST  
    
	
 IF(@CompanyID IS NULL OR @CompanyID = 0) SET @CompanyID = 1

  SELECT  cref.CandidateRefID  
   ,CREF.ContactPerson  
   ,CREF.RefFromCompany  
   ,CREF.Designation  
   ,CREF.ContactNumber  
   ,CREF.ExtensionNumber  
   ,CREF.RefEmail  
   ,CREF.YearsKnown  
   ,CREF.IsRefChecked  
   ,CREF.RefTypeID  
   ,CREF.RefNotes  
   ,CREF.CandidateID  
   ,rtm.RefTypeText  
   ,rtm.CompanyID       
  FROM CandidateReference cref WITH (NOLOCK)  
   LEFT OUTER JOIN RefTypeMaster rtm WITH (NOLOCK)   
   ON rtm.RefTypeID=cref.RefTypeID  
  WHERE cref.CandidateID=@CandidateID and (cref.CompanyID = @CompanyID 
   OR cref.CompanyID = 0)
  END TRY  
  BEGIN CATCH  
    EXEC uspErrorHandling  
  END CATCH;  
END

GO

