

CREATE PROCEDURE [Beta_Usp_Career_Get_CandidatePastEmployment] 
/*
Author		:	Apeksha Patel
Created ON.	:	25-March-2019
Description :	past Employment for individual candidate
Parameter	:	
exec [Beta_Usp_Career_Get_CandidatePastEmployment] @CandidateID=278732
exec [Beta_Usp_Career_Get_CandidatePastEmployment] @CandidatePastEmploymentID=1  
*/
/*
	Change History
	Sr,No       Name				 Date				Changes 
	1)			Shailesh Desai       12 SEPT 2023       Update Get Past Employment With IsActive = 1    
	=============================================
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
			where cpe.CandidateID=@CandidateID AND IsActive = 1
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
				    AND IsActive = 1
		END	
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

