

CREATE PROCEDURE [Beta_usp_IU_InsuranceTypeMaster]
	-- =============================================
	-- Author		: Sweta Rana
	-- Create date	: 23-08-2019
	-- Description	: Insert or update Insurance Type 
	-- Parameters	: Exec [Beta_usp_IU_InsuranceTypeMaster] 1,'Test',2374,1
	-- =============================================
		@InsuranceTypeID INT=0
		,@InsuranceName VARCHAR(100)=null
		,@CreatedOrModifiedBy INT=0
		,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF(@InsuranceName<>'' and @InsuranceName is not null)
		BEGIN

			IF ( @InsuranceTypeID=0
				OR	NOT EXISTS (
						SELECT 1
						FROM InsuranceTypeMaster
						WHERE InsuranceTypeID = @InsuranceTypeID
						)
					)
			BEGIN
				INSERT INTO [dbo].InsuranceTypeMaster(InsuranceName,CreatedBy,CreatedDate, CompanyID)
				VALUES (RTRIM(LTRIM(@InsuranceName)),@CreatedOrModifiedBy,GETDATE(),@CompanyID)

				SET @ID = IDENT_CURRENT('InsuranceTypeMaster')
			END
			ELSE
			BEGIN
				UPDATE [dbo].InsuranceTypeMaster
				SET InsuranceName = RTRIM(LTRIM(@InsuranceName))
				,ModifiedBy=@CreatedOrModifiedBy
				,ModifiedDate=GETDATE()
				,CompanyID=@CompanyID
				WHERE InsuranceTypeID = @InsuranceTypeID

				SET @ID = @InsuranceTypeID
			END
		END
		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

