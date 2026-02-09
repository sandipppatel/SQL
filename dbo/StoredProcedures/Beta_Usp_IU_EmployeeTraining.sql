
CREATE PROCEDURE [Beta_Usp_IU_EmployeeTraining]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 23-JAN-2019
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
@CreatedOrModifiedBy INT=0,
@CompanyID TINYINT = 0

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
						,CompanyID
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
						,GEtDate()
						,@CompanyID)

		SET @ID = IDENT_CURRENT('EmploymentTraining')

		EXEC Beta_usp_Insert_Training_Notification_ToUser @EmploymentOATXNID,@ID,@CreatedOrModifiedBy,@CompanyID 

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

