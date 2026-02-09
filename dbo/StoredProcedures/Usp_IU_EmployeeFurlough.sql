
CREATE PROCEDURE [Usp_IU_EmployeeFurlough]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 31-07-2018
-- Description	: Insert or update Employee Furlough
-- =============================================
@FurloughID INT =0,
@EmploymentOATXNID INT=0,
@Location VARCHAR(150)=NULL,
@StartDate DATETIME=NULL,
@EndDate DATETIME=NULL,
@ReturnDate DATETIME=NULL,
@CreatedOrModifiedBy INT=0

AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
			
			Insert Into EmployeeFurlough(
						EmploymentOATXNID
						,Location
						,StartDate
						,EndDate
						,ReturnDate
						,CreatedBy
						,CreatedDate
						)
					Values(@EmploymentOATXNID
						,@Location
						,@StartDate
						,@EndDate
						,@ReturnDate
						,@CreatedOrModifiedBy
						,GEtDate())

		SET @ID = IDENT_CURRENT('EmployeeFurlough')

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

