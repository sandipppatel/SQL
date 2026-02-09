
CREATE PROCEDURE [Usp_SC_IU_TenantSectionTxn]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 14-07-2021
-- =============================================
@TenantSectionTxnId AS INT = 0,
@TenantMasterId AS INT = 0,
@ClientMenuId AS INT = 0,
@SectionName AS NVARCHAR(128) = '',
@SectionContent AS NVARCHAR(MAX) = '',
@InternalStyle AS NVARCHAR(MAX) = NULL,
@InternalScript AS NVARCHAR(MAX) = NULL,
@ExternalStyle AS NVARCHAR(MAX) = NULL,
@ExternalScript AS NVARCHAR(MAX) = NULL,
@SortIndex AS TINYINT = 0,
@IsDynamicDataLoad AS BIT = 0,
@TenantDataSectionMasterId AS INT = 0,
@UserId AS INT = NULL
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		IF NOT EXISTS (SELECT TOP 1
					*
				FROM TenantSectionTxn TST WITH (NOLOCK)
				WHERE TST.TenantSectionTxnId = @TenantSectionTxnId)
		BEGIN
			BEGIN TRANSACTION;
			INSERT INTO [dbo].[TenantSectionTxn] ([TenantMasterId]
			, [ClientMenuId]
			, [TenantDataSectionMasterId]
			, [SectionName]
			, [SectionContent]
			, [InternalStyle]
			, [InternalScript]
			, [ExternalStyle]
			, [ExternalScript]
			, [IsDynamicDataLoad]
			, [SortIndex]
			, [CreatedBy]
			, [CreatedDate])
				VALUES (@TenantMasterId, @ClientMenuId, @TenantDataSectionMasterId, @SectionName, @SectionContent, @InternalStyle, @InternalScript, @ExternalStyle, @ExternalScript, @IsDynamicDataLoad, @SortIndex, @UserId, GETDATE())
			COMMIT TRANSACTION;
			SET @TenantSectionTxnId = IDENT_CURRENT('TenantSectionTxn');

			INSERT INTO [dbo].[TenantSectionHistoryTxn] ([TenantSectionTxnId], [TenantMasterId]
			, [ClientMenuId]
			, [TenantDataSectionMasterId]
			, [SectionName]
			, [SectionContent]
			, [InternalStyle]
			, [InternalScript]
			, [ExternalStyle]
			, [ExternalScript]
			, [IsDynamicDataLoad]
			, [SortIndex]
			, [CreatedBy]
			, [CreatedDate]) 
				SELECT
					[TenantSectionTxnId]
				   ,[TenantMasterId]
				   ,[ClientMenuId]
				   ,[TenantDataSectionMasterId]
				   ,[SectionName]
				   ,[SectionContent]
				   ,[InternalStyle]
				   ,[InternalScript]
				   ,[ExternalStyle]
				   ,[ExternalScript]
				   ,[IsDynamicDataLoad]
				   ,[SortIndex]
				   ,@UserId
				   ,GETDATE()
				FROM TenantSectionTxn WITH(NOLOCK)
				WHERE TenantSectionTxnId = @TenantSectionTxnId;
		END;
		ELSE
		BEGIN
			BEGIN TRANSACTION;

			INSERT INTO [dbo].[TenantSectionHistoryTxn] ([TenantSectionTxnId], [TenantMasterId]
			, [ClientMenuId]
			, [TenantDataSectionMasterId]
			, [SectionName]
			, [SectionContent]
			, [InternalStyle]
			, [InternalScript]
			, [ExternalStyle]
			, [ExternalScript]
			, [IsDynamicDataLoad]
			, [SortIndex]
			, [CreatedBy]
			, [CreatedDate]) 
				SELECT
					[TenantSectionTxnId]
				   ,[TenantMasterId]
				   ,[ClientMenuId]
				   ,[TenantDataSectionMasterId]
				   ,[SectionName]
				   ,[SectionContent]
				   ,[InternalStyle]
				   ,[InternalScript]
				   ,[ExternalStyle]
				   ,[ExternalScript]
				   ,[IsDynamicDataLoad]
				   ,[SortIndex]
				   ,@UserId
				   ,GETDATE()
				FROM TenantSectionTxn
				WHERE TenantSectionTxnId = @TenantSectionTxnId;
				 
			UPDATE [dbo].[TenantSectionTxn]
			SET [TenantMasterId] = @TenantMasterId
			   ,[ClientMenuId] = @ClientMenuId
			   ,[TenantDataSectionMasterId] = @TenantDataSectionMasterId
			   ,[SectionName] = @SectionName
			   ,[SectionContent] = @SectionContent
			   ,[InternalStyle] = @InternalStyle
			   ,[InternalScript] = @InternalScript
			   ,[ExternalStyle] = @ExternalStyle
			   ,[ExternalScript] = @ExternalScript
			   ,[IsDynamicDataLoad] = @IsDynamicDataLoad
			   ,[SortIndex] = @SortIndex
			  ,[UpdatedBy] = @UserId
			   ,[UpdatedDate] = GETDATE()
			WHERE TenantSectionTxnId = @TenantSectionTxnId;
			COMMIT TRANSACTION;
		END;
		SELECT
			@TenantSectionTxnId;
	END TRY
	BEGIN CATCH
		IF @@TRANCOUNT > 0
			ROLLBACK TRANSACTION;
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

