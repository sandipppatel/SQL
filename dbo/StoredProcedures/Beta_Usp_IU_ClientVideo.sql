CREATE PROCEDURE [Beta_Usp_IU_ClientVideo]
-- =============================================  
-- Author: Shailesh Desai  
-- Create date : 09-Oct-2018  
-- Description : Insert or update Client Video for individual   
/*Parameters : Exec [Beta_Usp_IU_ClientVideo]   
 
-- Hrishikesh Nangare  
-- Update :  Added  Linked server script   
-- Date : 16/02/2024   
*/
-- =============================================  
@ClientVideoID INT = 0
, @FileDocument VARBINARY(MAX) = NULL
, @FileType VARCHAR(255) = NULL
, @FileExtension VARCHAR(10) = NULL
, @FileName VARCHAR(300) = NULL
, @Description VARCHAR(255) = NULL
, @ClientID INT = 0
, @IsFileUpdate BIT = 0
, @CreatedOrModifiedBy INT = 0
, @CompanyID TINYINT = NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (@ClientVideoID = 0
			OR NOT EXISTS (SELECT
					1
				FROM ClientVideo WITH (NOLOCK)
				WHERE ClientVideoID = @ClientVideoID)
			)
		BEGIN
			INSERT INTO [dbo].ClientVideo (FileDocument
			, FileType
			, FileExtension
			, FileName
			, Description
			, ClientID
			, CreatedBy
			, CreatedDate
			, CompanyID)
				VALUES (@FileDocument, RTRIM(LTRIM(@FileType)), RTRIM(LTRIM(@FileExtension)), RTRIM(LTRIM(@FileName)), RTRIM(LTRIM(@Description)), @ClientID, @CreatedOrModifiedBy, GETDATE(), @CompanyID)

			SET @ID = IDENT_CURRENT('ClientVideo')
		END
		ELSE
		BEGIN
			IF @IsFileUpdate = 1
			BEGIN
				UPDATE [dbo].ClientVideo
				SET FileDocument = @FileDocument
				   ,FileType = RTRIM(LTRIM(@FileType))
				   ,FileExtension = RTRIM(LTRIM(@FileExtension))
				   ,FileName = RTRIM(LTRIM(@FileName))
				   ,Description = RTRIM(LTRIM(@Description))
				   ,ClientID = @ClientID
				   ,ModifiedBy = @CreatedOrModifiedBy
				   ,ModifiedDate = GETDATE()
				   ,CompanyID = @CompanyID
				WHERE ClientVideoID = @ClientVideoID
			END
			ELSE
			BEGIN
				UPDATE [dbo].ClientVideo
				SET Description = @Description
				   ,ClientID = @ClientID
				   ,ModifiedBy = @CreatedOrModifiedBy
				   ,ModifiedDate = GETDATE()
				   ,CompanyID = @CompanyID
				WHERE ClientVideoID = @ClientVideoID
			END

			SET @ID = @ClientVideoID
		END

		SELECT
			@ID

		--======================================================================================  
		-- Move data to HealthWorks Database From SourcePros  
		--======================================================================================  

		--IF (@ClientID > 0)
		--BEGIN
		--	DECLARE @IsLinked BIT
		--		   ,@LinkedServerName NVARCHAR(100)
		--		   ,@DatabaseName NVARCHAR(100)
		--		   ,@TalentChannelID INT = 0
		--		   ,@query NVARCHAR(MAX) = ''

		--	EXEC dbo.Usp_SC_LinkedServer_Existence @TalentChannelID = @TalentChannelID
		--										  ,@IsLinked = @IsLinked OUTPUT
		--										  ,@LinkedServerName = @LinkedServerName OUTPUT
		--										  ,@DatabaseName = @DatabaseName OUTPUT
		--										  ,@StoredProcedureName = NULL;

		--	DECLARE @LinkID VARCHAR(36)
		--		   ,@DynamicSQL NVARCHAR(MAX)
		--		   ,@RecordCheckQuery NVARCHAR(MAX) = NULL

		--	SELECT
		--		@LinkID = LinkID
		--	FROM ClientVideo WITH (NOLOCK)
		--	WHERE ClientVideoID = @ID

		--	IF (@LinkID IS NULL)
		--	BEGIN
		--		SET @LinkID = NEWID()
		--		UPDATE ClientVideo
		--		SET LinkID = @LinkID
		--		WHERE ClientVideoID = @ID
		--	END

		--	DECLARE @ClientLinkID VARCHAR(36)

		--	SELECT
		--		@FileDocument = cv.FileDocument
		--	   ,@FileType = cv.FileType
		--	   ,@FileExtension = cv.FileExtension
		--	   ,@FileName = cv.FileName
		--	   ,@Description = cv.Description
		--	   ,@ClientLinkID = cm.LinkID
		--	FROM ClientVideo cv WITH (NOLOCK)
		--	INNER JOIN ClientMaster cm WITH (NOLOCK)
		--		ON cm.ClientID = cv.ClientID
		--	WHERE cv.LINKID = @LinkID

		--	DECLARE @RecordCount INT

		--	SET @RecordCheckQuery =
		--	'SELECT @ClientID=ClientID  ' +
		--	'FROM [' + @LinkedServerName + '].[' + @DatabaseName + '].[dbo].ClientMaster ' +
		--	'WHERE LinkID= @ClientLinkID'

		--	EXEC sp_executesql @RecordCheckQuery
		--					  ,N'@ClientID INT output, @ClientLinkID VARCHAR(36)'
		--					  ,@ClientID OUTPUT
		--					  ,@ClientLinkID

		--	SELECT
		--		@ClientID AS ClientID

		--	--PRINT @RecordCheckQuery  

		--	SET @RecordCheckQuery =
		--	'SELECT @RecordCount=COUNT(1)  ' +
		--	'FROM [' + @LinkedServerName + '].[' + @DatabaseName + '].[dbo].ClientVideo ' +
		--	'WHERE LinkID= @LinkID'

		--	EXEC sp_executesql @RecordCheckQuery
		--					  ,N'@RecordCount INT output, @LinkID VARCHAR(36)'
		--					  ,@RecordCount OUTPUT
		--					  ,@LinkID

		--	SELECT
		--		@RecordCount

		--	IF (@RecordCount = 1)
		--	BEGIN
		--		SET @DynamicSQL = '  
  --     UPDATE [' + @LinkedServerName + '].[' + @DatabaseName + '].[dbo].ClientVideo  
  --     SET FileDocument=@FileDocument  
  --      ,FileType=@FileType  
  --      ,FileExtension=@FileExtension  
  --      ,FileName=@FileName  
  --      ,Description=@Description  
  --     WHERE LinkID=@LinkID'

		--		--PRINT @DynamicSQL  

		--		-- Execute the dynamic SQL  
		--		EXEC sp_executesql @DynamicSQL
		--						  ,N'@FileDocument VARBINARY(MAX), @FileType VARCHAR(300), @FileExtension VARCHAR(10), @FileName VARCHAR(255), @Description VARCHAR(255), @LinkID VARCHAR(36)'
		--						  ,@FileDocument
		--						  ,@FileType
		--						  ,@FileExtension
		--						  ,@FileName
		--						  ,@Description
		--						  ,@LinkID
		--	END
		--	ELSE
		--	BEGIN
		--		DECLARE @CompanyIDEH INT = 1
		--		SET @DynamicSQL = '  
  --     INSERT INTO [' + @LinkedServerName + '].[' + @DatabaseName + '].[dbo].ClientVideo  
  --      (FileDocument, FileType, FileExtension, FileName, Description, LinkID,CompanyID,ClientID)  
  --     VALUES  
  --      (@FileDocument, @FileType, @FileExtension, @FileName, @Description, @LinkID, @CompanyIDEH, @ClientID)'
		--		--PRINT @DynamicSQL  

		--		-- Execute the dynamic SQL  
		--		EXEC sp_executesql @DynamicSQL
		--						  ,N'@FileDocument VARBINARY(MAX), @FileType VARCHAR(300), @FileExtension VARCHAR(10), @FileName VARCHAR(255), @Description VARCHAR(255), @LinkID VARCHAR(36), @CompanyIDEH INT, @ClientID INT'
		--						  ,@FileDocument
		--						  ,@FileType
		--						  ,@FileExtension
		--						  ,@FileName
		--						  ,@Description
		--						  ,@LinkID
		--						  ,@CompanyIDEH
		--						  ,@ClientID
		--	END
		--END

		--BEGIN TRY
		--	EXEC sp_executesql @query;
		--END TRY
		--BEGIN CATCH
		--	EXEC dbo.Usperrorhandling
		--END CATCH;

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

