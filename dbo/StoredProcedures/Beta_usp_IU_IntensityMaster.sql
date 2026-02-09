


CREATE PROCEDURE [Beta_usp_IU_IntensityMaster]
-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 09/13/2017
-- Description	: [Usp_IU_IntensityMaster]
/*
	Parameters	:
				EXEC  [dbo].[Usp_IU_IntensityMaster]
				//Will provide you param soon		
*/
-- =============================================
	@IntensityMasterID int = 0
	,@IntensityLevel varchar(50) = NULL
	,@IntensityDescription varchar(500) = NULL
	,@IntensityColor varchar(50) = NULL
	,@IntensityTypeID int = 0	
	,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		DECLARE @ID INT

			IF(NOT EXISTS (SELECT 1 FROM [dbo].IntensityMaster Where IntensityMasterID = @IntensityMasterID)) 
				BEGIN
					INSERT INTO [dbo].IntensityMaster
					(
						IntensityLevel,
						IntensityDescription,
						IntensityColor,
						IntensityTypeID
						,CompanyID 
					)
					VALUES
					(
						@IntensityLevel,
						@IntensityDescription,
						@IntensityColor,
						@IntensityTypeID
						,@CompanyID 
					)
					SET @ID = IDENT_CURRENT('IntensityMaster')
				END
			ELSE
				BEGIN
					UPDATE [dbo].IntensityMaster
						SET IntensityLevel = @IntensityLevel,
						IntensityDescription = @IntensityDescription,
						IntensityColor = @IntensityColor,
						IntensityTypeID = @IntensityTypeID
						,CompanyID=@CompanyID
					WHERE IntensityMasterID = @IntensityMasterID
					SET @ID = @IntensityMasterID
				END

				SELECT @ID

		SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

