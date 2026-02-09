

CREATE PROCEDURE [Beta_usp_IU_ContractMaster]
-- =============================================
-- Author		: HARESH KYADA
-- Create date	: 09/12/2017
-- Description	: Insert or update ContractMaster for individual 
/*
	Parameters	: Exec [Usp_IU_ContractMaster] 
*/
-- =============================================
	@ContractID INT = 0
	,@ContractName VARCHAR(100) = NULL
	,@ContractNote VARCHAR(max) = NULL
	,@CompanyID TINYINT = 0
	,@IsActive BIT = 0
	,@ContractTypeID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (
				@ContractName <> ''
				AND @ContractName IS NOT NULL
				AND @ContractNote <> ''
				AND @ContractNote IS NOT NULL
				AND @CompanyID <> 0
				AND @CompanyID IS NOT NULL
				AND @ContractTypeID <> 0
				AND @ContractTypeID IS NOT NULL
				AND EXISTS (
						SELECT 1
						FROM CompanyMaster WITH (NOLOCK)
						WHERE CompanyID = @CompanyID
						)
				AND EXISTS (
						SELECT 1
						FROM ContractTypeMaster WITH (NOLOCK)
						WHERE ContractTypeID = @ContractTypeID
						)
				)
		BEGIN
			IF (@ContractID=0
				OR	NOT EXISTS (
						SELECT 1
						FROM ContractMaster WITH (NOLOCK)
						WHERE ContractID = @ContractID
						)
					)
			BEGIN
				INSERT INTO [dbo].ContractMaster (
					ContractName
					,ContractNote
					,CompanyID
					,IsActive
					,ContractTypeID
					)
				VALUES (
					 RTRIM(LTRIM(@ContractName))
					,@ContractNote
					,@CompanyID
					,@IsActive
					,@ContractTypeID
					)

				SET @ID = IDENT_CURRENT('ContractMaster')
			END
			ELSE
			BEGIN
				UPDATE [dbo].ContractMaster
				SET ContractName =RTRIM(LTRIM( @ContractName))
					,ContractNote = @ContractNote
					,CompanyID = @CompanyID
					,IsActive = @IsActive
					,ContractTypeID = @ContractTypeID
				WHERE ContractID = @ContractID

				SET @ID = @ContractID
			END
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

