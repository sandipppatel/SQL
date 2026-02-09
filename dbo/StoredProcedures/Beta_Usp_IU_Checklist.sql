


CREATE PROCEDURE [Beta_Usp_IU_Checklist]
-- =============================================        
-- Author  : Sweta Rana        
-- Create date : 25-3-2019        
-- Description : Insert CheckListDetails        

--  Shilpa Kulkarni        
--  Update :  Added  Linked server script         
---  Date : 03/08/2024        


-- =============================================        
@ClientID INT = 0,
@ClientName VARCHAR(100) = NULL,
@ClientAccountTypeID INT = 0,
@UserID INT = 0,
@Category VARCHAR(100) = NULL,
@ZIPCode VARCHAR(20) = NULL,
@ZIPCodeID INT = 0,
@CompanyID TINYINT = 0,
@SubProcessID INT = 0,
@EmailToCandidateID INT = 0,
@ClientTypeID INT = 0,
@ATTACH BETA_ATTACHMENTTYPE READONLY,
@checklistdata BETA_CHECKLISTANSWERTYPE READONLY
AS
BEGIN
	BEGIN TRY
		-- SET NOCOUNT ON added to prevent extra result sets from        
		SET NOCOUNT ON;
		DECLARE @ID INT = 0
			   ,@InnerSubProID INT = 0;
		DECLARE @ReplyWithOtherText VARCHAR(1000)
		DECLARE @RadioAnswer INT = 0;
		DECLARE @AddressID INT = 0

		IF EXISTS (SELECT
					1
				FROM ClientMaster WITH (NOLOCK)
				WHERE ClientID = @ClientID)
		BEGIN
			IF (@SubProcessID = 1)
			BEGIN
				--Client Details        
				UPDATE ClientMaster
				SET ClientAccountTypeID = @ClientAccountTypeID
				   ,ClientName = @ClientName
				   ,Category = @Category
				   ,ClientTypeID = @ClientTypeID
				WHERE ClientID = @ClientID

				--CLIENT ADDRESS                            
				IF (@ZIPCodeID = 0)
				BEGIN
					SELECT TOP 1
						@ZIPCodeID = ZIPCodeID
					FROM ZIPCodeMaster WITH (NOLOCK)
					WHERE zipcode = RTRIM(LTRIM(@ZIPCode));
				END;
				--SET AddressID for Clients        
				SELECT
					@AddressID = AddressID
				FROM ClientAddressTxn WITH (NOLOCK)
				WHERE ClientID = @ClientID;

				IF (@ZIPCodeID > 0)
				BEGIN
					IF NOT EXISTS (SELECT
								1
							FROM ClientAddressTxn WITH (NOLOCK)
							WHERE ClientID = @ClientID)
					BEGIN
						INSERT INTO [dbo].[AddressMaster] (Address1,
						Address2,
						ZIPCodeID,
						CompanyID,
						LinkID)
							VALUES ('', NULL, @ZIPCodeID, @CompanyID, NEWID());
						SET @AddressID = IDENT_CURRENT('AddressMaster');

						IF @AddressID > 0
						BEGIN
							INSERT INTO ClientAddressTxn (AddressID,
							ClientID,
							CompanyID,
							LinkID)
								VALUES (@AddressID, @ClientID, @CompanyID, NEWID());
						END;
					END;
					ELSE
					BEGIN
						UPDATE [dbo].[AddressMaster]
						SET ZIPCodeID = @ZIPCodeID
						   ,CompanyID = @CompanyID
						WHERE AddressID = @AddressID;
					END;
				END;

			END
		END

		IF (@ClientID = 0)
		BEGIN
			INSERT INTO [dbo].ClientMaster (ClientName,
			IsDisplayCareerPage,
			IsActive,
			ClientAccountTypeID,
			IsSubmissionConfirmationRequired,
			CreatedBy,
			CreatedDate,
			CompanyID,
			Category,
			ClientTypeID,
			LinkID)
				VALUES (RTRIM(LTRIM(@ClientName)), 0, 1, @ClientAccountTypeID, 0, @UserID, GETDATE(), @CompanyID, @Category, @ClientTypeID, NEWID());

			SET @ClientID = IDENT_CURRENT('ClientMaster');

			IF (@ClientID > 0)
			BEGIN
				--CLIENT ADDRESS        
				IF (@ZIPCodeID = 0)
				BEGIN
					SELECT TOP 1
						@ZIPCodeID = ZIPCodeID
					FROM ZIPCodeMaster WITH (NOLOCK)
					WHERE zipcode = RTRIM(LTRIM(@ZIPCode));
				END;

				--SET AddressID for Clients        
				SELECT
					@AddressID = AddressID
				FROM ClientAddressTxn WITH (NOLOCK)
				WHERE ClientID = @ClientID;

				IF (@ZIPCodeID > 0)
				BEGIN
					IF NOT EXISTS (SELECT
								1
							FROM ClientAddressTxn WITH (NOLOCK)
							WHERE ClientID = @ClientID)
					BEGIN
						INSERT INTO [dbo].[AddressMaster] (Address1,
						Address2,
						ZIPCodeID,
						CompanyID,
						LinkID)
							VALUES ('', NULL, @ZIPCodeID, @CompanyID, NEWID());
						SET @AddressID = IDENT_CURRENT('AddressMaster');
						IF @AddressID > 0
						BEGIN
							INSERT INTO ClientAddressTxn (AddressID,
							ClientID,
							CompanyID,
							LinkID)
								VALUES (@AddressID, @ClientID, @CompanyID, NEWID());
						END;
					END;
					ELSE
					BEGIN
						UPDATE [dbo].[AddressMaster]
						SET ZIPCodeID = @ZIPCodeID
						   ,CompanyID = @CompanyID
						WHERE AddressID = @AddressID;
					END;
				END;
			END;
		END;

		IF (@ClientID > 0)
		BEGIN
			IF EXISTS (SELECT
						1
					FROM @checklistdata t)
			BEGIN
				BEGIN TRANSACTION;
				UPDATE [CheckListProcessTXN]
				SET Answer = t.Answer
				   ,RepliedWithOtherText = t.RepliedWithOtherText
				   ,ModifiedBy = @UserID
				   ,ModifiedDate = GETDATE()
				FROM @checklistdata t
				WHERE t.CheckListProcessTXNID = [CheckListProcessTXN].[CheckListProcessTXNID]
				AND CompanyID = @CompanyID;

				--SWETA START        
				SELECT
					@ReplyWithOtherText = t.RepliedWithOtherText
				   ,@RadioAnswer = t.Answer
				   ,@InnerSubProID = t.CheckListSubProcessID
				FROM @checklistdata t
				WHERE t.CheckListProcessTXNID = 0;

				--IF((@ReplyWithOtherText IS NOT NULL) OR (@RadioAnswer IS NOT NULL))        
				--    or ((@ReplyWithOtherText != '') OR (@RadioAnswer != '') )        
				--BEGIN        
				INSERT INTO [dbo].[CheckListProcessTXN] (CheckListSubProcessID,
				UserID,
				ClientID,
				CreatedDate,
				CreatedBy,
				--ModifiedDate,        
				--ModifiedBy,        
				CompanyID,
				Answer,
				RepliedWithOtherText,
				HeadSubProcessID,
				EmailToCandidateID,
				LinkID)
					SELECT
						CheckListSubProcessID
					   ,@UserID
					   ,@ClientID
					   ,GETDATE()
					   ,@UserID
					   ,
						--GETDATE(),        
						--@UserID,        
						@CompanyID
					   ,Answer
					   ,RepliedWithOtherText
					   ,@SubProcessID
					   ,@EmailToCandidateID
					   ,NEWID()
					FROM @checklistdata t
					WHERE t.CheckListProcessTXNID = 0
					AND ((t.RepliedWithOtherText IS NOT NULL
					AND t.RepliedWithOtherText != '')
					OR (t.Answer IS NOT NULL
					AND t.Answer >= 0));


				--END        
				--ELSE IF((@ReplyWithOtherText IS NULL) AND (@RadioAnswer IS NULL))        
				-- BEGIN        
				--IF EXISTS(SELECT 1 from CheckListSubProcessMaster WITH(NOLOCK) where IsAttachment=1 AND SubProcessID=@InnerSubProID)        
				--BEGIN-        
				INSERT INTO [dbo].[CheckListProcessTXN] (CheckListSubProcessID,
				UserID,
				ClientID,
				CreatedDate,
				CreatedBy,
				--ModifiedDate,        
				--ModifiedBy,        
				CompanyID,
				Answer,
				RepliedWithOtherText,
				HeadSubProcessID,
				EmailToCandidateID,
				LinkID)
					SELECT
						CheckListSubProcessID
					   ,@UserID
					   ,@ClientID
					   ,GETDATE()
					   ,@UserID
					   ,
						--GETDATE(),        
						--@UserID,        
						@CompanyID
					   ,Answer
					   ,RepliedWithOtherText
					   ,@SubProcessID
					   ,@EmailToCandidateID
					   ,NEWID()
					FROM @checklistdata t
					INNER JOIN CheckListSubProcessMaster CL WITH (NOLOCK)
						ON t.CheckListSubProcessID = CL.SubProcessID
					WHERE ((t.CheckListProcessTXNID = 0
					AND CL.IsAttachment = 1)
					OR (t.CheckListProcessTXNID = 0
					AND @EmailToCandidateID >= 0))
					AND ((t.RepliedWithOtherText IS NULL
					OR t.RepliedWithOtherText = '')
					AND (t.Answer IS NULL));
				--END;        
				--END;         
				--SWETA END              
				IF EXISTS (SELECT
							1
						FROM @checklistdata t
						WHERE t.CheckListProcessTXNID > 0)
				BEGIN
					SELECT TOP 1
						@ID = CheckListProcessTXNID
					FROM @checklistdata t
					WHERE t.CheckListProcessTXNID > 0;
				END;
				ELSE
				BEGIN
					SET @ID = IDENT_CURRENT('CheckListProcessTXN');
				END;
				IF @ID > 0
				BEGIN
					INSERT INTO CheckListAttachment (CheckListProcessTXNID,
					AttachmentName,
					AttachedDocument,
					DocumentExtension,
					DocumentType,
					CreatedModifiedDate,
					CompanyID,
					LinkID)
						SELECT
							@ID
						   ,AttachmentName
						   ,AttachedDocument
						   ,DocumentExtension
						   ,DocumentType
						   ,GETDATE()
						   ,@CompanyID
						   ,NEWID()
						FROM @ATTACH;
				END;
				COMMIT TRANSACTION;
			END;
		END;
		IF @@trancount = 0
		BEGIN
			SELECT
				@ClientID ClientID
			   ,'Success' AS [Status];
		END;
		----------------------------  Client CheckList  Transaction to  insert update  in Linked Server         
		-- IF (@ClientID > 0)
		-- BEGIN
			--DECLARE @IsLinked BIT
			--	   ,@LinkedServerName NVARCHAR(100)
			--	   ,@DatabaseName NVARCHAR(100)
			--	   ,@TalentChannelID INT = 0
			--	   ,@query NVARCHAR(MAX) = ''
			--	   ,@LinkID VARCHAR(36) = NULL
			--	   ,@SubProcessName VARCHAR(100) = NULL
			--	   ,@LinkIDListAttachment VARCHAR(36) = NULL
			--	   ,@LinkIDForClient VARCHAR(36) = NULL

			--EXEC dbo.Usp_SC_LinkedServer_Existence          
			-- @TalentChannelID = @TalentChannelID,        
			-- @IsLinked = @IsLinked OUTPUT,          
			-- @LinkedServerName = @LinkedServerName OUTPUT,          
			-- @DatabaseName = @DatabaseName OUTPUT,          
			-- @StoredProcedureName = 'Beta_Usp_LinkedServer_IU_Checklist';         


			--SELECT
			--	@LinkIDListAttachment = LinkID
			--FROM CheckListAttachment WITH (NOLOCK)
			--WHERE CheckListProcessTXNID = @ID
			--SELECT
			--	@LinkID = LinkID
			--FROM CheckListProcessTXN WITH (NOLOCK)
			--WHERE CheckListProcessTXNID = @ID

			--SET @SubProcessName = (SELECT
			--		subProcessname
			--	FROM CheckListSubProcessMaster
			--	WHERE HeadSubProcessID = @SubProcessID)


			--SELECT
			--	@LinkIDForClient = LinkID
			--FROM ClientMaster WITH (NOLOCK)
			--WHERE ClientID = @ClientID

			--IF (ISNULL(@IsLinked, 0) = 1)
			--BEGIN
			--	BEGIN TRY

			--		SET @query = 'EXEC [' + @LinkedServerName + '].[' + @DatabaseName + '].dbo.Beta_Usp_LinkedServer_IU_Checklist   
   --  @ClientName = ' + ISNULL('N''' + REPLACE(@ClientName, '''', '''''') + '''', 'NULL') + ',        
   --  @ClientAccountTypeID = ' + ISNULL(CAST(@ClientAccountTypeID AS VARCHAR(3)), 'NULL') + ',        
   --  @Category = ' + ISNULL('N''' + REPLACE(@Category, '''', '''''') + '''', 'NULL') + ',        
   --  @ZIPCode = ' + ISNULL('N''' + REPLACE(@ZIPCode, '''', '''''') + '''', 'NULL') + ',        
   --  @ZIPCodeID = ' + ISNULL(CAST(@ZIPCodeID AS VARCHAR(10)), 'NULL') + ',        
   --  @EmailToCandidateID = ' + ISNULL(CAST(@EmailToCandidateID AS NVARCHAR(10)), 'NULL') + ',        
   --  @ClientTypeID = ' + ISNULL(CAST(@ClientTypeID AS NVARCHAR(10)), 'NULL') + ',                  
   --  @LinkID = ' + ISNULL('N''' + REPLACE(@LinkID, '''', '''''') + '''', 'NULL') + ',        
   --  @LinkIDForClient = ' + ISNULL('N''' + REPLACE(@LinkIDForClient, '''', '''''') + '''', 'NULL')


			--		EXEC sp_executesql @query;

			--		------------------- Logic  For Table Value Parameters to insert in LINKED SERVER         
			--		DECLARE @SQLQuery NVARCHAR(MAX)
			--			   ,@CheckListQuery NVARCHAR(MAX)
			--			   ,@ClientQuery NVARCHAR(MAX)
			--			   ,@TxnIDQuery NVARCHAR(MAX)
			--			   ,@ClientIDEH INT = 0
			--			   ,@CheckListSubProcessIDEH INT = 0
			--			   ,@SubPID INT = 0

			--		SET @ClientQuery = 'SET @ClientIDEH = ISNULL((SELECT ClientID FROM [' + @LinkedServerName + '].[' + @DatabaseName + '].dbo.ClientMaster         
   --   WITH (NOLOCK) WHERE LinkID = @LinkIDForClient), 0);'

			--		EXEC sp_executesql @ClientQuery
			--						  ,N'@LinkIDForClient VARCHAR(36), @ClientIDEH INT OUTPUT'
			--						  ,@LinkIDForClient
			--						  ,@ClientIDEH OUTPUT


			--		----------------------  logic to get CheckListSubProcessID        
			--		SET @CheckListQuery = N'SELECT @CheckListSubProcessIDEH = SubProcessID FROM [' + @LinkedServerName + '].[' + @DatabaseName + '].dbo.CheckListSubProcessMaster         
   --  WHERE subProcessname = @SubProcessName AND HeaDSubProcessID = @SubProcessID'

			--		EXEC sp_executesql @CheckListQuery
			--						  ,N'@SubProcessName VARCHAR(136), @SubProcessID INT, @CheckListSubProcessIDEH INT OUTPUT'
			--						  ,@SubProcessName
			--						  ,@SubProcessID
			--						  ,@CheckListSubProcessIDEH OUTPUT


			--		IF EXISTS (SELECT
			--					1
			--				FROM @checklistdata t)
			--			AND @ClientIDEH > 0
			--		BEGIN

			--			DECLARE @TblCheckList AS TABLE (
			--				ID INT IDENTITY (1, 1)
			--			   ,CheckListSubProcessID INT
			--			   ,RepliedWithOtherText VARCHAR(MAX) NULL
			--			   ,Answer BIT NULL
			--			   ,HeadSubProcessID INT
			--			   ,LinkID VARCHAR(36) NULL
			--			)
			--			INSERT INTO @TblCheckList (CheckListSubProcessID, RepliedWithOtherText, Answer, HeadSubProcessID, LinkID)
			--				SELECT
			--					@CheckListSubProcessIDEH
			--				   ,RepliedWithOtherText
			--				   ,Answer
			--				   ,HeadSubProcessID
			--				   ,LinkID
			--				FROM CheckListProcessTXN WITH (NOLOCK)
			--				WHERE ClientID = @ClientID
			--			DECLARE @Min INT
			--				   ,@Max INT
			--			SELECT
			--				@Min = MIN(ID)
			--			   ,@Max = MAX(ID)
			--			FROM @TblCheckList

			--			WHILE (@Min <= @Max)
			--			BEGIN

			--			DECLARE @LinkIDCP VARCHAR(36)
			--				   ,@CheckListProcessTXNID INT
			--				   ,@CheckListSubProcessID INT
			--				   ,@HeadSubProcessID INT
			--				   ,@RepliedWithOtherText VARCHAR(MAX) = NULL
			--				   ,@Answer BIT = NULL
			--				   ,@CheckListProcessTXNIDEH INT = 0
			--				   ,@RecordCheckQuery NVARCHAR(500)
			--				   ,@DynamicSQL NVARCHAR(MAX)



			--			SELECT
			--				@LinkIDCP = LinkID
			--			   ,@CheckListSubProcessID = CheckListSubProcessID
			--			   ,@RepliedWithOtherText = RepliedWithOtherText
			--			   ,@Answer = Answer
			--			   ,@HeadSubProcessID = HeadSubProcessID
			--			FROM @TblCheckList
			--			WHERE ID = @Min
			--			SELECT
			--				'abc'
			--			SELECT
			--				*
			--			FROM @TblCheckList
			--			SELECT
			--				@LinkIDCP
			--			IF (@LinkIDCP IS NULL)
			--			BEGIN

			--				SET @LinkIDCP = NEWID()
			--				UPDATE [CheckListProcessTXN]
			--				SET LinkID = @LinkIDCP
			--				WHERE CheckListProcessTXNID = @CheckListProcessTXNID
			--			END

			--			SET @RecordCheckQuery =
			--			'SELECT @CheckListProcessTXNIDEH=CheckListProcessTXNID  ' +
			--			'FROM [' + @LinkedServerName + '].[' + @DatabaseName + '].[dbo].[CheckListProcessTXN] ' +
			--			'WHERE LinkID= @LinkIDCP'

			--			EXEC sp_executesql @RecordCheckQuery
			--							  ,N'@CheckListProcessTXNIDEH INT output, @LinkIDCP VARCHAR(36)'
			--							  ,@CheckListProcessTXNIDEH OUTPUT
			--							  ,@LinkIDCP

			--			IF (@CheckListProcessTXNIDEH > 0)
			--			BEGIN

			--				SET @DynamicSQL = '  
   --        UPDATE [' + @LinkedServerName + '].[' + @DatabaseName + '].[dbo].CheckListProcessTXN  
   --        SET CheckListSubProcessID=@CheckListSubProcessID,  
   --         UserID=1,  
   --         ClientID=@ClientIDEH,  
   --         ModifiedDate=GETDATE(),  
   --         ModifiedBy=1,  
   --         CompanyID=1,  
   --         Answer=@Answer,  
   --         RepliedWithOtherText=@RepliedWithOtherText,  
   --         HeadSubProcessID=@HeadSubProcessID              
   --        WHERE LinkID=@LinkIDCP'

			--				EXEC sp_executesql @DynamicSQL
			--								  ,N'@CheckListSubProcessID INT, @ClientIDEH INT, @Answer BIT,   
   --       @RepliedWithOtherText VARCHAR(MAX), @HeadSubProcessID INT, @LinkIDCP VARCHAR(36)'
			--								  ,@CheckListSubProcessID
			--								  ,@ClientIDEH
			--								  ,@Answer
			--								  ,@RepliedWithOtherText
			--								  ,@HeadSubProcessID
			--								  ,@LinkIDCP

			--			END
			--			ELSE
			--			BEGIN

			--				SET @DynamicSQL = '  
   --        INSERT INTO [' + @LinkedServerName + '].[' + @DatabaseName + '].[dbo].CheckListProcessTXN  
   --          (CheckListSubProcessID  
   --          ,UserID  
   --          ,ClientID  
   --          ,CreatedDate  
   --          ,CreatedBy  
   --          ,CompanyID  
   --          ,Answer  
   --          ,RepliedWithOtherText  
   --          ,HeadSubProcessID  
   --          ,LinkID)  
   --        VALUES  
   --         (@CheckListSubProcessID, 1, @ClientIDEH, GETDATE(), 1, 1,@Answer,@RepliedWithOtherText,@HeadSubProcessID,@LinkIDCP)'

			--				EXEC sp_executesql @DynamicSQL
			--								  ,N'@CheckListSubProcessID INT, @ClientIDEH INT, @Answer BIT, @RepliedWithOtherText VARCHAR(MAX), @HeadSubProcessID INT,@LinkIDCP VARCHAR(36)'
			--								  ,@CheckListSubProcessID
			--								  ,@ClientIDEH
			--								  ,@Answer
			--								  ,@RepliedWithOtherText
			--								  ,@HeadSubProcessID
			--								  ,@LinkIDCP

			--			END
			--			SET @Min = @Min + 1
			--			END


			--		END

			--		--documents  
			--		IF (@ClientIDEH > 0)
			--		BEGIN
			--			SELECT
			--				ROW_NUMBER() OVER (ORDER BY cc.CheckListProcessTXNID DESC) RowNum
			--			   ,CheckListAttachmentID
			--			   ,cc.CheckListProcessTXNID
			--			   ,cc.AttachedDocument
			--			   ,cc.AttachmentName
			--			   ,cc.DocumentExtension
			--			   ,cc.DocumentType
			--			   ,cc.LinkID
			--			   ,CT.LinkID AS ParentLinkID INTO #tmp
			--			FROM CheckListAttachment cc WITH (NOLOCK)
			--			INNER JOIN CheckListProcessTXN CT WITH (NOLOCK)
			--				ON CT.CheckListProcessTXNID = cc.CheckListProcessTXNID
			--			WHERE ClientID = @ClientID
			--			SELECT
			--				*
			--			FROM #tmp
			--			DECLARE @Minx INT
			--				   ,@Maxx INT
			--			SELECT
			--				@Minx = MIN(RowNum)
			--			   ,@Maxx = MAX(RowNum)
			--			FROM #tmp
			--			WHILE (@Minx <= @Maxx)
			--			BEGIN
			--			DECLARE @LinkIDx VARCHAR(36)
			--				   ,@CheckListProcessTXNIDx INT
			--				   ,@AttachedDocument VARBINARY(MAX)
			--				   ,@AttachmentName VARCHAR(300)
			--				   ,@DocumentExtension VARCHAR(10)
			--				   ,@DocumentType VARCHAR(255)
			--				   ,@ParentLinkID VARCHAR(36)
			--				   ,@CheckListAttachmentID INT
			--				   ,@CheckListProcessTXNIDEHA INT
			--				   ,@RecordCheckQueryA NVARCHAR(MAX)
			--				   ,@CheckListAttachmentIDEH INT = 0
			--			SELECT
			--				@LinkIDx = LinkID
			--			   ,@CheckListAttachmentID = CheckListAttachmentID
			--			   ,@CheckListProcessTXNIDx = CheckListProcessTXNID
			--			   ,@AttachedDocument = AttachedDocument
			--			   ,@AttachmentName = AttachmentName
			--			   ,@DocumentExtension = DocumentExtension
			--			   ,@DocumentType = DocumentType
			--			   ,@ParentLinkID = ParentLinkID

			--			FROM #tmp
			--			WHERE RowNum = @Minx

			--			IF (@LinkIDx IS NULL)
			--			BEGIN

			--				SET @LinkIDx = NEWID()
			--				UPDATE CheckListAttachment
			--				SET LinkID = @LinkIDCP
			--				WHERE CheckListAttachmentID = @CheckListAttachmentID
			--			END

			--			IF (@ParentLinkID IS NOT NULL)
			--			BEGIN

			--				SET @RecordCheckQueryA =
			--				'SELECT @CheckListProcessTXNIDEHA = CheckListProcessTXNID ' +
			--				'FROM [' + @LinkedServerName + '].[' + @DatabaseName + '].[dbo].[CheckListProcessTXN] ' +
			--				'WHERE LinkID = @ParentLinkID';

			--				EXEC sp_executesql @RecordCheckQueryA
			--								  ,N'@CheckListProcessTXNIDEHA INT OUTPUT, @ParentLinkID VARCHAR(36)'
			--								  ,@CheckListProcessTXNIDEHA OUTPUT
			--								  ,@ParentLinkID;
			--				IF (@CheckListProcessTXNIDEHA > 0)
			--				BEGIN

			--					SET @RecordCheckQueryA =
			--					'SELECT @CheckListAttachmentIDEH=CheckListAttachmentID  ' +
			--					'FROM [' + @LinkedServerName + '].[' + @DatabaseName + '].[dbo].[CheckListAttachment] ' +
			--					'WHERE LinkID= @LinkIDx'

			--					EXEC sp_executesql @RecordCheckQueryA
			--									  ,N'@CheckListAttachmentIDEH INT output, @LinkIDx VARCHAR(36)'
			--									  ,@CheckListAttachmentIDEH OUTPUT
			--									  ,@LinkIDx

			--					IF (@CheckListAttachmentIDEH > 0)
			--					BEGIN

			--						SET @RecordCheckQueryA = '  
   --              UPDATE [' + @LinkedServerName + '].[' + @DatabaseName + '].[dbo].CheckListAttachment  
   --              SET CheckListProcessTXNID=@CheckListProcessTXNIDEHA,  
   --               AttachmentName=@AttachmentName,  
   --               AttachedDocument=@AttachedDocument,  
   --               DocumentExtension=@DocumentExtension,  
   --               DocumentType=@DocumentType,  
   --               CreatedModifiedDate=GETDATE(),  
   --               CompanyID=1,  
   --                 LinkID=@LinkIDx  
   --              WHERE LinkID=@LinkIDx'

			--						-- Execute the dynamic SQL  
			--						EXEC sp_executesql @RecordCheckQueryA
			--										  ,N'@CheckListProcessTXNIDEHA INT, @AttachmentName VARCHAR(300),@AttachedDocument VARBINARY(MAX), @DocumentExtension VARCHAR(10), @DocumentType VARCHAR(255), @LinkIDx VARCHAR(36)'
			--										  ,@CheckListProcessTXNIDEHA
			--										  ,@AttachmentName
			--										  ,@AttachedDocument
			--										  ,@DocumentExtension
			--										  ,@DocumentType
			--										  ,@LinkIDx
			--					END
			--					ELSE
			--					BEGIN

			--						SET @RecordCheckQueryA = '  
   --               INSERT INTO [' + @LinkedServerName + '].[' + @DatabaseName + '].[dbo].CheckListAttachment  
   --                 (CheckListProcessTXNID,  
   --                 AttachmentName,  
   --                 AttachedDocument,  
   --                 DocumentExtension,  
   --                 DocumentType,  
   --                 CreatedModifiedDate,  
   --                 CompanyID,  
   --                 LinkID)  
   --               VALUES  
   --                (@CheckListProcessTXNIDEHA, @AttachmentName, @AttachedDocument, @DocumentExtension,@DocumentType,getdate(),1,@LinkIDx)'
			--						EXEC sp_executesql @RecordCheckQueryA
			--										  ,N'@CheckListProcessTXNIDEHA INT, @AttachmentName VARCHAR(300),@AttachedDocument VARBINARY(MAX), @DocumentExtension VARCHAR(10), @DocumentType VARCHAR(255), @LinkIDx VARCHAR(36)'
			--										  ,@CheckListProcessTXNIDEHA
			--										  ,@AttachmentName
			--										  ,@AttachedDocument
			--										  ,@DocumentExtension
			--										  ,@DocumentType
			--										  ,@LinkIDx
			--					END

			--				END
			--			END
			--			SET @Minx = @Minx + 1
			--			END
			--			DROP TABLE #tmp
			--		END

			--	END TRY
			--	BEGIN CATCH
			--		EXEC dbo.Usperrorhandling
			--	END CATCH;
			--END

		-- END

	END TRY
	BEGIN CATCH
		EXEC dbo.uspErrorHandling;
	END CATCH;
END;

GO

