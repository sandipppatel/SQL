  
CREATE PROCEDURE [Beta_usp_IsExist_Candidate]   
/*  
Author  : Nikita  
Created ON. : 13/1/2016  
Description : check whether candidate exist for same email or phone number other than provided candidateid  
History: 
	Update Date	:03/25/2025
	Updated BY	:Haresh Kyada	
	DESC: added companyID 
Parameter : exec [usp_IsExist_Candidate] @CandidateID=1 --always provide either phone or email  
       exec [usp_IsExist_Candidate] @Email=N'chowsonya@yahoo.com'  
    exec [usp_IsExist_Candidate]'7327546142',Null,870090  
    exec [usp_IsExist_Candidate] '','',0  
    exec [usp_IsExist_Candidate]'7327546142','tuna7@comcast.net',0  
*/  
 @Phone VARCHAR(15)=NULL,  
 @Email VARCHAR(255)=NULL,  
 @CandidateID int=0, 
 @CompnayID INT=1
AS  
  
BEGIN  
  BEGIN TRY  
    SET NOCOUNT ON  
   
  --Declare @ID int=0  
   IF(@CompnayID=0)
	SET @CompnayID=NULL

  Select top 1 CandidateID from CandidateMaster cand With (Nolock) where     
  (Email =CASE WHEN @Email<>'' AND @Email IS NOT NULL THEN @Email END  
  OR  
  Mobile=CASE WHEN @Phone<>'' AND @Phone IS NOT NULL THEN @Phone END  
  OR   
  Home = CASE WHEN @Phone<>'' AND @Phone IS NOT NULL THEN @Phone END       
  )  
  and  
  CandidateID<>@CandidateID  AND CompanyID=ISNull(@CompnayID,1)
  
   --SELECT top 1 CandidateID FROM(  
   --  Select  CandidateID from CandidateMaster With (Nolock) where Email =  @Email   
   --  Union all     
   --  Select  CandidateID from CandidateMaster With (Nolock) where Mobile =  @Phone  
   --  Union all     
   --  Select  CandidateID from CandidateMaster cand With (Nolock) where Home =  @Phone     
   -- ) X WHERE X.CandidateID not in( @CandidateID)  
    
   
  
  END TRY  
  BEGIN CATCH  
    EXEC uspErrorHandling  
  END CATCH;  
END

GO

