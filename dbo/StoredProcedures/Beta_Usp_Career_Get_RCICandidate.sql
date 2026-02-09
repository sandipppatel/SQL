
CREATE PROCEDURE [Beta_Usp_Career_Get_RCICandidate] 
/*
Author		:	Apeksha
Created ON.	:	14/03/2019
Description :	RCICandidate for individual RCICandidateID
Parameter	:	
exec [Beta_Usp_Career_Get_RCICandidate] @RCICandidateID=1
exec [Beta_Usp_Career_Get_RCICandidate] @RCIEmail=N'nikitashah@rangam.com'
*/
 @RCICandidateID INT = 0
 ,@RCIEmail varchar(255)=null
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
			(@RCICandidateID<>0 AND RCIC.RCICandidateID =@RCICandidateID) 
			OR	  
			(@RCIEmail<>'' AND @RCIEmail IS NOT NULL AND RCIC.Email =@RCIEmail)
		  )
			
	
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

