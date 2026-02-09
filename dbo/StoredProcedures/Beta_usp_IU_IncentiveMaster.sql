

CREATE PROCEDURE [Beta_usp_IU_IncentiveMaster]
-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 09/13/2017
-- Description	: Insert or update IncentiveMaster for individual 
/*
	Parameters	: Exec [Usp_IU_IncentiveMaster] 
					@IncentiveID=1
					,@IncentiveTitle=N'Preliminary - 1'
					,@IncentiveDescription=N'Preliminary maturity incentive. Period is less than 1 year.'
*/
-- =============================================
	@IncentiveID INT = 0
	,@IncentiveTitle VARCHAR(50) = NULL
	,@IncentiveDescription VARCHAR(250) = NULL
	,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (
				@IncentiveTitle <> ''
				AND @IncentiveTitle IS NOT NULL
				)
		BEGIN
			IF (
					NOT EXISTS (
						SELECT 1
						FROM IncentiveMaster WITH (NOLOCK)
						WHERE IncentiveID = @IncentiveID
						)
					)
			BEGIN
				INSERT INTO [dbo].IncentiveMaster (
					IncentiveTitle
					,IncentiveDescription
					,CompanyID 
					)
				VALUES (
					@IncentiveTitle
					,@IncentiveDescription
					,@CompanyID 
					)

				SET @ID = IDENT_CURRENT('IncentiveMaster')
			END
			ELSE
			BEGIN
				UPDATE [dbo].IncentiveMaster
				SET IncentiveTitle = @IncentiveTitle
					,IncentiveDescription = @IncentiveDescription
					,CompanyID=@CompanyID
				WHERE IncentiveID = @IncentiveID

				SET @ID = @IncentiveID
			END
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

