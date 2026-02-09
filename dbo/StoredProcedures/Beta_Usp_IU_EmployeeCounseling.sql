CREATE PROCEDURE [Beta_Usp_IU_EmployeeCounseling]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 21-01-2019
-- Description	: Insert or update Employee Counseling
-- =============================================
@CounsellingID INT =0,
@EmploymentOATXNID INT=0,
@StartDate DATETIME=NULL,
@EndDate DATETIME=NULL,
@Rate NUMERIC(8,2) = NULL,
@Purpose VARCHAR(4000) = NULL,
@IsComplete bit=0,
@HRComments VARCHAR(4000)  = NULL,
@CreatedOrModifiedBy INT=0,
@CompanyID TINYINT = 0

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
						,CompanyID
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
						,GEtDate()
						,@CompanyID)

		SET @ID = IDENT_CURRENT('EmploymentCounselling')

		EXEC Beta_usp_Insert_Counselling_Notification_ToUser @EmploymentOATXNID,@ID,@CreatedOrModifiedBy,@CompanyID

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

