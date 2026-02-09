

CREATE PROCEDURE [usp_Get_CandidateReferenceEmail] 
/*
Author		:	Nehal T
Created ON.	:	07/06/2017
Description :	Get the latest record with Total how many times email has been sent to candidate
Parameter	:	exec [usp_Get_CandidateReferenceEmail] @CandidateID=97				
*/
 @CandidateID INT = 0
AS
BEGIN
  BEGIN TRY
    SET NOCOUNT ON
	IF(@CandidateID<>0)
		BEGIN
		-- It will get the latest record with Total how many times email has been sent to candidate
			SELECT TOP 1 COUNT(CandidateID) OVER() AS TotalTimesEmailSent,  
					RefMailSentDate, --LastSentDate, 
					ISNULL(UM.DisplayUserName,SUBSTRING(UM.UserEmail,0,CHARINDEX('@',UM.UserEmail,0))) As RefMailSentBy --LastSentBy
			FROM CandidateReferenceEmail CRE INNER JOIN USERMASTER UM ON CRE.RefMailSentByUser = UM.UserID
			WHERE CandidateID = @CandidateID ORDER BY RefMailSentDate DESC	
		END	
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

