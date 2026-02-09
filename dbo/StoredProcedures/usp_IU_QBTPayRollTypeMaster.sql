CREATE PROCEDURE [usp_IU_QBTPayRollTypeMaster]
-- =============================================
-- Author		: Nehal T
-- Create date	: 10-07-2016
-- Description	: Insert or update QBTPayRollTypeMaster 
-- Parameters	: Exec [Usp_IU_QBTPayRollTypeMaster] 'Salary'
-- =============================================
 @QBTPayRollTypeID INT=0
,@QBTPayRollTypeText VARCHAR(150)= ''
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF(@QBTPayRollTypeText<>'' and @QBTPayRollTypeText is not null)
			BEGIN
				IF (@QBTPayRollTypeID =0 or NOT EXISTS (SELECT 1 FROM QBTPayRollTypeMaster WHERE QBTPayRollTypeID = @QBTPayRollTypeID))
					BEGIN
						INSERT INTO [dbo].QBTPayRollTypeMaster (
							QBTPayRollTypeText					
							)
						VALUES (
							RTRIM(LTRIM(@QBTPayRollTypeText))					
							)

						SET @ID = IDENT_CURRENT('QBTPayRollTypeMaster')
					END
				ELSE
					BEGIN
						UPDATE [dbo].QBTPayRollTypeMaster
						SET QBTPayRollTypetext = RTRIM(LTRIM(@QBTPayRollTypeText))
					
						WHERE QBTPayRollTypeID = @QBTPayRollTypeID

						SET @ID = @QBTPayRollTypeID
					END
			END
		SELECT @ID

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

