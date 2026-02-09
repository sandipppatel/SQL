
CREATE PROCEDURE [Usp_SC_Career_Get_RCICandidate]
/*
Author		:	Suchit Khunt
Created ON.	:	19 Oct 2021
Description :	RCICandidate for apply without registration
-- Replica From Usp_Career_Get_RCICandidate 
*/
 @CandidateID INT = 0
 ,@Email varchar(255)=null
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON

	SELECT 
		RCIC.RCICandidateID
		  ,RCIC.Email
		  ,RCIC.FileContent
		  ,RCIC.FileType
		  ,RCIC.FileExtension
		  ,RCIC.FileName
		FROM RCICandidate RCIC WITH (NOLOCK)
	WHERE ( 
			(@CandidateID<>0 AND RCIC.RCICandidateID =@CandidateID) 
			OR	  
			(@Email<>'' AND @Email IS NOT NULL AND RCIC.Email =@Email)
		  )
			
	
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

