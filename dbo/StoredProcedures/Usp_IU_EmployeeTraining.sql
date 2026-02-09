
CREATE PROCEDURE [Usp_IU_EmployeeTraining]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 20-08-2018
-- Description	: Insert or update Employee Training
-- =============================================
@EmploymentTrainingID INT =0,
@EmploymentOATXNID INT=0,
@StartDate DATETIME=NULL,
@EndDate DATETIME=NULL,
@EmploymentTrainingPurposeID INT =0,
@CourseName Varchar(250) = NULL,
@IsAffectPerformance bit=0,
@Reason Varchar(500)  = NULL,
@CreatedOrModifiedBy INT=0

AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
			
			Insert Into EmploymentTraining(
						 EmploymentOATXNID						
						,StartDate
						,EndDate
						,EmploymentTrainingPurposeID
						,CourseName
						,IsAffectPerformance
						,Reason
						,CreatedBy
						,CreatedDate
						)
					Values(
						@EmploymentOATXNID						
						,@StartDate
						,@EndDate
						,@EmploymentTrainingPurposeID
						,@CourseName
						,@IsAffectPerformance
						,@Reason
						,@CreatedOrModifiedBy
						,GEtDate())

		SET @ID = IDENT_CURRENT('EmploymentTraining')

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

