
CREATE PROCEDURE [Usp_IU_EmployeeVerification]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 31-07-2018
-- Description	: Insert or update Employee Verification
-- =============================================
@EmploymentVerificationID INT =0,
@EmploymentOATXNID INT=0,
@StartDate DATETIME=NULL,
@EndDate DATETIME=NULL,
@EmploymentPurposeID INT=0,
@CreatedOrModifiedBy INT=0

AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
			
			Insert Into EmploymentVerification(
						EmploymentOATXNID						
						,StartDate
						,EndDate
						,EmploymentPurposeID
						,CreatedBy
						,CreatedDate
						)
					Values(
						@EmploymentOATXNID						
						,@StartDate
						,@EndDate
						,@EmploymentPurposeID
						,@CreatedOrModifiedBy
						,GEtDate())

		SET @ID = IDENT_CURRENT('EmploymentVerification')

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

