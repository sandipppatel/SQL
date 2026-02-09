

CREATE PROCEDURE [Usp_RTN_Get_CandidatePastEmployment] 
/*
Author		:	SAndip Patel	 
Created ON.	:	30/11/2018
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
					,cpe.JobTitle
					,cpe.CandidateID
					, CASE WHEN ROW_NUMBER() OVER(ORDER BY cpe.StartDate DESC) = 1 THEN 1 ELSE 0 END IsCurrrentEmployement
				from CandidatePastEmployment cpe WITH (NOLOCK)
			where cpe.CandidateID=@CandidateID  AND IsActive <> 1 ORDER BY cpe.StartDate DESC
		END				
	IF(@CandidatePastEmploymentID<>0)
		BEGIN
			 Select CandidatePastEmploymentID
				   ,EmployerName
				   ,StartDate
				   ,EndDate
				   ,Comments
				   ,Location
				   ,JobTitle
				   ,CandidateID
					, CASE WHEN ROW_NUMBER() OVER(ORDER BY StartDate DESC) = 1 THEN 1 ELSE 0 END IsCurrrentEmployement
				from CandidatePastEmployment WITH (NOLOCK)
			where CandidatePastEmploymentID= @CandidatePastEmploymentID  AND IsActive <> 1  ORDER BY StartDate DESC
		END	
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

