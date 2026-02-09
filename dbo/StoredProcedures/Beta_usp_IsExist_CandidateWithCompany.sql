
CREATE PROCEDURE [Beta_usp_IsExist_CandidateWithCompany]   
/*  
Author  : Nikita  
Created ON. : 13/1/2016  
Description : check whether candidate exist for same email or phone number other than provided candidateid  
Parameter : exec [usp_IsExist_Candidate] @CandidateID=1 --always provide either phone or email  
       exec [usp_IsExist_Candidate] @Email=N'chowsonya@yahoo.com'  
    exec [usp_IsExist_Candidate]'7327546142',Null,870090  
    exec [usp_IsExist_Candidate] '','',0  
    exec [usp_IsExist_Candidate]'7327546142','tuna7@comcast.net',0  
*/  
 @Phone VARCHAR(15)=NULL,  
 @Email VARCHAR(255)=NULL,  
 @CompanyID int = 0, 
 @CandidateID int=0  
AS  
  
BEGIN  
  BEGIN TRY  
    SET NOCOUNT ON  
   
  --Declare @ID int=0  
   
  Select top 1 CandidateID from CandidateMaster cand With (Nolock) where   
  CompanyID = @CompanyID AND
  (Email =CASE WHEN @Email<>'' AND @Email IS NOT NULL THEN @Email END  
  OR  
  Mobile=CASE WHEN @Phone<>'' AND @Phone IS NOT NULL THEN @Phone END  
  OR   
  Home = CASE WHEN @Phone<>'' AND @Phone IS NOT NULL THEN @Phone END       
  )  
  and  
  CandidateID<>@CandidateID   
  
  END TRY  
  BEGIN CATCH  
    EXEC uspErrorHandling  
  END CATCH;  
END

GO

