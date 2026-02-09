



CREATE PROCEDURE [usp_Get_RCICandidate] 
/*
Author		:	Nikita
Created ON.	:	13/1/2016
Description :	RCICandidate for individual RCICandidateID
Parameter	:	
exec [usp_Get_RCICandidate] @RCICandidateID=1
exec [usp_Get_RCICandidate] @RCIEmail=N'nikitashah@rangam.com'
*/
 @RCICandidateID INT = 0
 ,@RCIEmail varchar(255)=null
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON

	select rcic.RCICandidateID
		  ,rcic.Email
		  ,rcic.FileContent
		  ,rcic.FileType
		  ,rcic.FileExtension
		  ,rcic.FileName
		from RCICandidate rcic with (nolock)
	where ( 
			(@RCICandidateID<>0 and rcic.RCICandidateID =@RCICandidateID) 
			or	  
			(@RCIEmail<>'' and @RCIEmail is not null and rcic.Email =@RCIEmail)
		  )
			
	
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

