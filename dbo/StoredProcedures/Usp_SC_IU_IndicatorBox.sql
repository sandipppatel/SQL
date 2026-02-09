
CREATE PROCEDURE[Usp_SC_IU_IndicatorBox]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 13/05/2022
-- Description:	Insert / Update Indicator Box
-- =============================================
@IndicatorBoxMasterID AS INT = 0,
@ClientID AS INT = 0,
@ViewScoreSection AS NVARCHAR(MAX) = '',
@ContactAccessibilitySection AS NVARCHAR(MAX) = '',
@ScoreBreakdownSection AS NVARCHAR(MAX) = '',
@VideoSection AS NVARCHAR(MAX) = '',
@LearnMoreSection AS NVARCHAR(MAX) = '',
@EnablePostToSourceAbled AS NVARCHAR(MAX) = '',
@UserID AS INT = 0,
@InternalStyle AS NVARCHAR(MAX) = '',
@InternalScript AS NVARCHAR(MAX) = '',
@Layout AS NVARCHAR(MAX) = ''
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY	
		IF NOT EXISTS (SELECT TOP 1 1 FROM IndicatorBoxMaster WITH(NOLOCK) WHERE ClientID = @ClientID)
		BEGIN
		BEGIN TRANSACTION;
			INSERT INTO [dbo].[IndicatorBoxMaster]
		       ([ClientID]
		       ,[ViewScoreSection]
		       ,[ContactAccessibilitySection]
		       ,[ScoreBreakdownSection]
		       ,[VideoSection]
		       ,[LearnMoreSection]
			   ,[Layout]
			   ,[InternalStyle]
			   ,[InternalScript]
		       ,[EnablePostToSourceAbled]
		       ,[IsActive]
		       ,[CreatedDate]
		       ,[CreatedBy])
			VALUES
		       (@ClientId
		       ,@ViewScoreSection
		       ,@ContactAccessibilitySection
		       ,@ScoreBreakdownSection
		       ,@VideoSection
		       ,@LearnMoreSection
			   ,@Layout
			   ,@InternalStyle
			   ,@InternalScript
		       ,@EnablePostToSourceAbled
		       ,1
		       ,GETUTCDATE()
		       ,@UserID);
		COMMIT TRANSACTION;
		SET @IndicatorBoxMasterID = IDENT_CURRENT('IndicatorBoxMaster');
		END;
		ELSE
		BEGIN
		BEGIN TRANSACTION;
			UPDATE [dbo].[IndicatorBoxMaster]
			SET [ViewScoreSection] = @ViewScoreSection
			   ,[ContactAccessibilitySection] = @ContactAccessibilitySection 
			   ,[ScoreBreakdownSection] = @ScoreBreakdownSection 
			   ,[VideoSection] = @VideoSection 
			   ,[LearnMoreSection] = @LearnMoreSection 
			   ,[Layout] = @Layout
			   ,[InternalStyle] = @InternalStyle
			   ,[InternalScript] = @InternalScript
			   ,[EnablePostToSourceAbled] = @EnablePostToSourceAbled  
			   ,[UpdatedDate] =GETUTCDATE()
			   ,[UpdatedBy] = @UserID
			WHERE ClientID = @ClientID

			SET @IndicatorBoxMasterID = (SELECT TOP 1 IndicatorBoxMasterID FROM IndicatorBoxMaster WITH(NOLOCK) WHERE ClientID = @ClientID);

		COMMIT TRANSACTION;
		END; 
	SELECT @IndicatorBoxMasterID;
	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

