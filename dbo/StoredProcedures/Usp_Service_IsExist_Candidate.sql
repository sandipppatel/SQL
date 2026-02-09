
CREATE PROCEDURE [Usp_Service_IsExist_Candidate]
/*
Author		:	Shailesh Desai
Created ON.	:	01/June/2023
Description :	check whether candidate exist for same phone number other than provided candidateid
*/
 @Mobile VARCHAR(15)=NULL,
 @Email VARCHAR(255)=NULL,
 @CompanyID INT = 1
 
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON
	
		--Declare @ID int=0
	
		Select top 1 CandidateID from CandidateMaster cand With (Nolock) where 		
		(Email =CASE WHEN @Email<>'' AND @Email IS NOT NULL THEN @Email END
		OR
		Mobile=CASE WHEN @Mobile<>'' AND @Mobile IS NOT NULL THEN @Mobile END
		OR 
		Home = CASE WHEN @Mobile<>'' AND @Mobile IS NOT NULL THEN @Mobile END					
		)			
		
		--and
		--CandidateID<>@CandidateID
	

  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

