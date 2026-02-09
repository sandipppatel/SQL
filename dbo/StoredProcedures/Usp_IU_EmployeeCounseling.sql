
CREATE PROCEDURE [Usp_IU_EmployeeCounseling]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 17-08-2018
-- Description	: Insert or update Employee Counseling
-- =============================================
@CounsellingID INT =0,
@EmploymentOATXNID INT=0,
@StartDate DATETIME=NULL,
@EndDate DATETIME=NULL,
@Rate NUMERIC(8,2) = NULL,
@Purpose VARCHAR(500) = NULL,
@IsComplete bit=0,
@HRComments VARCHAR(500)  = NULL,
@CreatedOrModifiedBy INT=0

AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
			
			INSERT INTO EmploymentCounselling(
						EmploymentOATXNID						
						,StartDate
						,EndDate
						,Rate
						,Purpose
						,IsComplete
						,HRComments
						,CreatedBy
						,CreatedDate
						)
					Values(
						@EmploymentOATXNID						
						,@StartDate
						,@EndDate
						,@Rate
						,@Purpose
						,@IsComplete
						,@HRComments
						,@CreatedOrModifiedBy
						,GEtDate())

		SET @ID = IDENT_CURRENT('EmploymentCounselling')

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

