

CREATE PROCEDURE [Beta_usp_IU_QBTPayRollTypeMaster]
-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 09/13/2017
-- Description	: Insert or update QBTPayRollTypeMaster 
-- Parameters	: Exec [Usp_IU_QBTPayRollTypeMaster] 'Salary'
-- =============================================
 @QBTPayRollTypeID INT=0
,@QBTPayRollTypeText VARCHAR(150)= ''
,@CompanyID TINYINT=NULL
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
							QBTPayRollTypeText,CompanyID 					
							)
						VALUES (
							RTRIM(LTRIM(@QBTPayRollTypeText))					
							,@CompanyID )

						SET @ID = IDENT_CURRENT('QBTPayRollTypeMaster')
					END
				ELSE
					BEGIN
						UPDATE [dbo].QBTPayRollTypeMaster
							SET QBTPayRollTypetext = RTRIM(LTRIM(@QBTPayRollTypeText))
								,CompanyID=@CompanyID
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

