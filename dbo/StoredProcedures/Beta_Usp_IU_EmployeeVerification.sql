
CREATE PROCEDURE [Beta_Usp_IU_EmployeeVerification]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 17-01-2019
-- Description	: Insert or update Employee Verification
-- =============================================
@EmploymentVerificationID INT =0,
@EmploymentOATXNID INT=0,
@StartDate DATETIME=NULL,
@EndDate DATETIME=NULL,
@EmploymentPurposeID INT=0,
@CreatedOrModifiedBy INT=0,
@CompanyID TINYINT = 0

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
						,CompanyID
						)
					Values(
						@EmploymentOATXNID						
						,@StartDate
						,@EndDate
						,@EmploymentPurposeID
						,@CreatedOrModifiedBy
						,GEtDate()
						,@CompanyID)

		SET @ID = IDENT_CURRENT('EmploymentVerification')

		EXEC Beta_usp_Insert_Verification_Notification_ToUser @EmploymentOATXNID,@ID,@CreatedOrModifiedBy,@CompanyID

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

