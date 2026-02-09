
CREATE PROCEDURE [Beta_usp_IU_MSPMaster]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 20-Aug-2020
-- Description	: Insert or update MSPMaster for individual 
-- Parameters	: Exec [Beta_usp_IU_MSPMaster] 1,N'Acro XRM'
-- =============================================
 @MSPMasterID INT=0
,@MSPName VARCHAR(50)= NULL
,@CompanyID TINYINT=NULL

AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		IF(@MSPName <>'' and @MSPName is not null)
		BEGIN
			IF (@MSPMasterID = 0 or NOT EXISTS (SELECT 1 FROM MSPMaster WHERE MSPMasterID = @MSPMasterID))
			BEGIN
				INSERT INTO [dbo].MSPMaster(
					MSPName
					,CompanyID					
					)
				VALUES (
					RTRIM(LTRIM(@MSPName))
					,@CompanyID					
					)

				SET @ID = IDENT_CURRENT('MSPMaster')
			END
			ELSE
			BEGIN
				UPDATE [dbo].MSPMaster
				SET MSPName = RTRIM(LTRIM(@MSPName))
				,CompanyID = @CompanyID					
				WHERE MSPMasterID = @MSPMasterID

				SET @ID = @MSPMasterID
			END
		END
		SELECT @ID

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

