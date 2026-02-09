
CREATE PROCEDURE [Usp_IU_EmploymentShiftChange]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 04-SEP-2018
-- Description	: Insert or update Employment Shift Change
-- =============================================
@EmploymentShiftChangeID INT =0,
@EmploymentOATXNID INT=0,
@StartDate DATETIME=NULL,
@EndDate DATETIME=NULL,
@CurrentShiftTimeStart Varchar(8) = NULL,
@CurrentShiftTimeEnd Varchar(8) = NULL,
@NewShiftTimeStart Varchar(8) = NULL,
@NewShiftTimeEnd Varchar(8) = NULL,
@IsTemporary bit=0,
@TillDate DATETIME=NULL,
@CreatedOrModifiedBy INT=0

AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
			
			Insert Into EmploymentShiftChange(
						 EmploymentOATXNID						
						,StartDate
						,EndDate
						,CurrentShiftTimeStart
						,CurrentShiftTimeEnd
						,NewShiftTimeStart
						,NewShiftTimeEnd
						,IsTemporary
						,TillDate
						,CreatedBy
						,CreatedDate
						)
					Values(
						@EmploymentOATXNID						
						,@StartDate
						,@EndDate
						,@CurrentShiftTimeStart
						,@CurrentShiftTimeEnd
						,@NewShiftTimeStart
						,@NewShiftTimeEnd
						,@IsTemporary
						,@TillDate
						,@CreatedOrModifiedBy
						,GEtDate())

		SET @ID = IDENT_CURRENT('EmploymentShiftChange')

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

