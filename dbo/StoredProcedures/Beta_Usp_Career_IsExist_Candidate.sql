

CREATE PROCEDURE [Beta_Usp_Career_IsExist_Candidate] 
/*
Author		:	Apeksha Patel
Created ON.	:	14/03/2019
Description :	check whether candidate exist for same email or phone number other than provided candidateid
Parameter	:	exec [Beta_Usp_Career_IsExist_Candidate] @CandidateID=1 --always provide either phone or email
			    exec [Beta_Usp_Career_IsExist_Candidate] @Email=N'chowsonya@yahoo.com'
				exec [Beta_Usp_Career_IsExist_Candidate]'7327546142',Null,870090
				exec [Beta_Usp_Career_IsExist_Candidate] '','',0
				exec [Beta_Usp_Career_IsExist_Candidate]'7327546142','tuna7@comcast.net',0
*/
 @Phone VARCHAR(15)=NULL,
 @Email VARCHAR(255)=NULL,
 @CandidateID int=0
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON
	
		--Declare @ID int=0
	
		Select top 1 CandidateID from CandidateMaster cand With (Nolock) where 		
		(Email =CASE WHEN @Email<>'' AND @Email IS NOT NULL THEN @Email END
		OR
		Mobile=CASE WHEN @Phone<>'' AND @Phone IS NOT NULL THEN @Phone END
		OR 
		Home = CASE WHEN @Phone<>'' AND @Phone IS NOT NULL THEN @Phone END					
		)
		and
		CandidateID<>@CandidateID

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

