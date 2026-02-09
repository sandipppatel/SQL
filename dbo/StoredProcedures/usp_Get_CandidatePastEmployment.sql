

CREATE PROCEDURE [usp_Get_CandidatePastEmployment] 
/*
Author		:	Nikita
Created ON.	:	29/10/2015
Description :	past Employment for individual candidate
Parameter	:	
exec [usp_Get_CandidatePastEmployment] @CandidateID=278732
exec [usp_Get_CandidatePastEmployment] @CandidatePastEmploymentID=1  
*/
 @CandidateID INT = 0
 ,@CandidatePastEmploymentID int=0
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON

	IF(@CandidateID<>0)
		BEGIN
			select  cpe.CandidatePastEmploymentID
					,cpe.EmployerName
					,cpe.StartDate
					,cpe.EndDate
					,cpe.Comments
					,cpe.Location
					,cpe.CandidateID
					,cpe.JobTitle
				from CandidatePastEmployment cpe with (nolock)
			where cpe.CandidateID=@CandidateID AND IsActive <> 1
		END				
	IF(@CandidatePastEmploymentID<>0)
		BEGIN
			 Select CandidatePastEmploymentID
				   ,EmployerName
				   ,StartDate
				   ,EndDate
				   ,Comments
				   ,Location
				   ,CandidateID
				   ,JobTitle
				from CandidatePastEmployment  with (nolock)
			where CandidatePastEmploymentID= @CandidatePastEmploymentID
				    AND IsActive <> 1
		END	
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

