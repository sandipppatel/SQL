CREATE PROCEDURE [Beta_Usp_IU_ClientGeneralDocument]
	-- =============================================
	-- Author: Sweta Rana
	-- Create date	: 31-oct-2018
	-- Description	: Insert or update Client General Document for individual 
	/*Parameters	: Exec [Beta_Usp_IU_ClientGeneralDocument] 
*/
	-- =============================================
	@ClientGeneralDocumentID INT = 0
	,@FileDocument VARBINARY(MAX)=NULL
	,@FileType VARCHAR(255) = NULL
	,@FileExtension VARCHAR(10) = NULL
	,@FileName VARCHAR(300) = NULL	
	,@Description VARCHAR(255) = NULL
	,@ClientID INT = 0
	,@IsFileUpdate BIT=0
	,@Highlight VARCHAR(255) = NULL
	,@CreatedOrModifiedBy INT = 0
	,@CompanyID tinyint = 0
	,@DocumentType INT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		IF (@ClientGeneralDocumentID = 0)
			BEGIN
				INSERT INTO [dbo].ClientGeneralDocument (
					FileDocument
					,FileType
					,FileExtension
					,FileName
					,Description
					,ClientID
					,CreatedBy
					,CreatedDate
					,CompanyID
					,DocumentType
					)
				VALUES (
					@FileDocument
					,RTRIM(LTRIM(@FileType))
					,RTRIM(LTRIM(@FileExtension))
					,RTRIM(LTRIM(@FileName))
					,RTRIM(LTRIM(@Description))
					,@ClientID
					,@CreatedOrModifiedBy
					,GETDATE()
					,@CompanyID
					,@DocumentType
					)

				SET @ID = IDENT_CURRENT('ClientGeneralDocument')
			END
		ELSE
			BEGIN
				IF @IsFileUpdate=1 
					BEGIN
						UPDATE [dbo].ClientGeneralDocument
						SET FileDocument = @FileDocument
							,FileType = RTRIM(LTRIM(@FileType))
							,FileExtension = RTRIM(LTRIM(@FileExtension))
							,FileName = RTRIM(LTRIM(@FileName))							
							,Description = RTRIM(LTRIM(@Description))
							,ClientID = @ClientID
							,ModifiedBy = @CreatedOrModifiedBy
							,ModifiedDate = GETDATE()
							,DocumentType=@DocumentType
						WHERE ClientGeneralDocumentID = @ClientGeneralDocumentID
						AND CompanyID=@CompanyID
					END
				ELSE
					BEGIN
						UPDATE [dbo].ClientGeneralDocument
						SET Description = @Description
							,ClientID = @ClientID
							,ModifiedBy = @CreatedOrModifiedBy
							,ModifiedDate = GETDATE()
							,DocumentType=@DocumentType
						WHERE ClientGeneralDocumentID = @ClientGeneralDocumentID
						AND CompanyID=@CompanyID
					END

				SET @ID = @ClientGeneralDocumentID
			END
		IF @ID <> 0 AND @ID IS NOT NULL
			BEGIN
				IF @Highlight <> ' ' AND @Highlight IS NOT NULL
					BEGIN
						Insert Into ClientGeneralDocumentHighlight(
							ClientGeneralDocumentID
							,Highlight
							,CreatedBy
							,CreatedDate
							,CompanyID
							)
						VALUES (
								@ID
								,@Highlight
								,@CreatedOrModifiedBy
								,GETDATE()
								,@CompanyID
								)
					END					
			END

		SELECT @ID
		--IF(@ID>0)
		--	BEGIN
		--		--Move record to Healthwork Check only LinkServer Here--
		--		DECLARE @IsLinked BIT
		--			,@LinkedServerName NVARCHAR(100)  
		--			,@DatabaseName NVARCHAR(100)
		--			,@TalentChannelID INT = 0
		--			,@query NVARCHAR(MAX)=''								
		--			,@DynamicSQL NVARCHAR(MAX)=''

		--		EXEC dbo.Usp_SC_LinkedServer_Existence  
		--			@TalentChannelID = @TalentChannelID,
		--			@IsLinked = @IsLinked OUTPUT,  
		--			@LinkedServerName = @LinkedServerName OUTPUT,  
		--			@DatabaseName = @DatabaseName OUTPUT,  
		--			@StoredProcedureName = NULL;
				
		--		IF(ISNULL(@IsLinked,0)=1)
		--			BEGIN
		--				DECLARE @LinkID VARCHAR(36)
		--					,@ClientLinkID varchar(36)
		--					,@EHClientID INT=0
		--					,@RecordCount  INT
		--					,@RecordCheckQuery NVARCHAR(MAX)
							

		--					SELECT @LinkID=CD.LinkID
		--						,@ClientLinkID=cm.LinkID
		--					FROM ClientGeneralDocument cd with(nolock) 
		--						inner join Clientmaster CM with(nolock)
		--							ON CM.ClientID=cd.ClientID
		--						 WHERE  cd.ClientGeneralDocumentID = @ID
							
		--					IF(@LinkID IS NULL)
		--						BEGIN
		--							SET @LinkID=NEWID()
		--							UPDATE ClientGeneralDocument SET LinkID=@LinkID WHERE  ClientGeneralDocumentID = @ID
		--						END

		--						SET @RecordCheckQuery = 
		--							'SELECT @EHClientID=ClientID  ' +
		--							'FROM [' + @LinkedServerName + '].['+@DatabaseName+'].[dbo].ClientMaster '+
		--							'WHERE LinkID= @ClientLinkID'
																				
		--						print @RecordCheckQuery		
								
		--						EXEC sp_executesql @RecordCheckQuery, N'@EHClientID INT output, @ClientLinkID VARCHAR(36)', @EHClientID output,  @ClientLinkID	


		--						SET @RecordCheckQuery = 
		--							'SELECT @RecordCount=COUNT(1)  ' +
		--							'FROM [' + @LinkedServerName + '].['+@DatabaseName+'].[dbo].ClientGeneralDocument '+
		--							'WHERE LinkID= @LinkID'

																				
		--						print @RecordCheckQuery
												
		--						EXEC sp_executesql @RecordCheckQuery, N'@RecordCount INT output, @LinkID VARCHAR(36)', @RecordCount output,  @LinkID					 
		--						--if record exist then update
		--						IF(@RecordCount=1)
		--							BEGIN
		--								IF @IsFileUpdate=1 
		--									BEGIN
		--										SET @DynamicSQL = '
		--											UPDATE [' + @LinkedServerName + '].['+@DatabaseName+'].[dbo].ClientGeneralDocument
		--											SET FileDocument = @FileDocument
		--											,FileType = RTRIM(LTRIM(@FileType))
		--											,FileExtension = RTRIM(LTRIM(@FileExtension))
		--											,FileName = RTRIM(LTRIM(@FileName))							
		--											,Description = RTRIM(LTRIM(@Description))
		--											,ClientID = @EHClientID
		--											,ModifiedBy = 1
		--											,ModifiedDate = GETDATE()
		--											,DocumentType=@DocumentType
		--											WHERE LinkID=@LinkID'

		--										print @DynamicSQL
		--										-- Execute the dynamic SQL
		--										EXEC sp_executesql @DynamicSQL, N'@FileDocument VARBINARY(MAX), @FileType VARCHAR(300), @FileExtension VARCHAR(10), @FileName VARCHAR(300),@Description VARCHAR(255),@EHClientID INT,@DocumentType INT,@LinkID VARCHAR(36)', @FileDocument, @FileType, @FileExtension,@FileName,@Description,@EHClientID, @DocumentType,@LinkID
		--									END
		--								ELSE
		--									BEGIN
		--										SET @DynamicSQL = '
		--											UPDATE [' + @LinkedServerName + '].['+@DatabaseName+'].[dbo].ClientGeneralDocument
		--											SET Description = RTRIM(LTRIM(@Description))
		--												,DocumentType=@DocumentType
		--											WHERE LinkID=@LinkID'

		--										print @DynamicSQL
		--										-- Execute the dynamic SQL
		--										EXEC sp_executesql @DynamicSQL, N'@Description VARCHAR(255),@DocumentType INT,@LinkID VARCHAR(36)', @Description, @DocumentType,@LinkID
		--									END
		--							END
		--						ELSE
		--							BEGIN
		--								SET @DynamicSQL = '
		--									INSERT INTO [' + @LinkedServerName + '].[' + @DatabaseName + '].[dbo].ClientGeneralDocument
		--										(FileDocument, FileType, FileExtension, FileName, Description, ClientID, CreatedBy, CreatedDate, DocumentType, LinkID,CompanyID)
		--									VALUES
		--										(@FileDocument, RTRIM(LTRIM(@FileType)), RTRIM(LTRIM(@FileExtension)), RTRIM(LTRIM(@FileName)), RTRIM(LTRIM(@Description)), @EHClientID, 1, GETDATE(), @DocumentType, @LinkID,1)'

		--								-- Print the dynamic SQL
		--								PRINT @DynamicSQL

		--								-- Execute the dynamic SQL
		--								EXEC sp_executesql @DynamicSQL, N'@FileDocument VARBINARY(MAX), @FileType VARCHAR(300), @FileExtension VARCHAR(10), @FileName VARCHAR(300), @Description VARCHAR(255), @EHClientID INT, @DocumentType INT, @LinkID VARCHAR(36)', @FileDocument, @FileType, @FileExtension, @FileName, @Description, @EHClientID, @DocumentType, @LinkID

		--							END

		--						--highlight record 
		--						IF @Highlight <> ' ' AND @Highlight IS NOT NULL
		--							BEGIN
		--								DECLARE @EHClientGeneralDocumentID INT=0
		--								SET @RecordCheckQuery = 
		--								'SELECT @EHClientGeneralDocumentID=ClientID  ' +
		--								'FROM [' + @LinkedServerName + '].['+@DatabaseName+'].[dbo].ClientGeneralDocument '+
		--								'WHERE LinkID= @LinkID'
																				
		--								print @RecordCheckQuery		
								
		--								EXEC sp_executesql @RecordCheckQuery, N'@EHClientGeneralDocumentID INT output, @LinkID VARCHAR(36)', @EHClientGeneralDocumentID output,  @LinkID	

		--								IF(@EHClientGeneralDocumentID>0)
		--									BEGIN
		--										SET @DynamicSQL = '
		--										INSERT INTO [' + @LinkedServerName + '].[' + @DatabaseName + '].[dbo].ClientGeneralDocumentHighlight
		--											(ClientGeneralDocumentID, Highlight, CreatedBy, CreatedDate,CompanyID)
		--										VALUES
		--											(@EHClientGeneralDocumentID,@Highlight, 1, GETDATE(),1)'

		--										-- Print the dynamic SQL
		--										PRINT @DynamicSQL

		--										-- Execute the dynamic SQL
		--										EXEC sp_executesql @DynamicSQL, N'@EHClientGeneralDocumentID INT, @Highlight VARCHAR(255)', @EHClientGeneralDocumentID, @Highlight

		--									END
		--							END		


		--			END
		--	END
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

