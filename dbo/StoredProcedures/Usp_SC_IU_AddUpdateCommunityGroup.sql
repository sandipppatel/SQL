
CREATE PROCEDURE[Usp_SC_IU_AddUpdateCommunityGroup]
-- =============================================
-- Author		:Vishakha Thorave
-- Create date	:13/12/2022
-- Description	:Insert Multiple Member for Scource Connect Manage your Team Page
--Command       :exec Usp_SC_IU_AddUpdateCommunityGroup 12,0,'test','test','1,2'
-- =============================================
@UserID INT=0,
@CommunityGroupID INT= 0,
@GroupName Varchar(100) = null,
@Description Varchar(255) = null,
@ModuleIds Varchar(100) = null,
@CommunityClientID INT= 0,
@CommunityMemberID INT= 0,
@CommunityRoleID INT= 1,
@FileName VARCHAR(300) = NULL,
@FileContent VARBINARY(max) = NULL,
@FileType VARCHAR(255) = NULL,
@FileExtension VARCHAR(10)= NULL

AS
     BEGIN
         SET NOCOUNT ON;
         BEGIN TRY
		 declare @ID int = 0

		    DECLARE @tblModule AS TABLE
				(ID INT IDENTITY(1, 1),
					tempModule INT);
   
			    IF(@CommunityGroupID = 0)
				    BEGIN
		 			  INSERT INTO dbo.CommunityGroupMaster
					(GroupName,
					 CreatedBy,
					 Createddate,
					 IsActive,
					 GroupDescription,
					 CommunityClientID
					)
				VALUES
					(@GroupName,
					 @UserID,
					 GETDATE(),
					 1,
					 @Description,
					 @CommunityClientID
					);
					
					SET @CommunityGroupID = IDENT_CURRENT('CommunityGroupMaster')

					IF(@CommunityGroupID>0)
						BEGIN
						  INSERT INTO CommunityGroupMemberRoleTxn
								(CommunityGroupID,
								CommunityMemberID,
								CommunityRoleID,
								IsApproved,
								CreatedBy,
								MemberActionID,
								ActionTakenDate,
								CreatedDate,
								ActionTakenBy)
						   VALUES
							  (@CommunityGroupID,
							  @CommunityMemberID,
							  @CommunityRoleID
							  ,1
							  ,@CommunityMemberID
							  ,2 --apprvoed
							  ,GETDATE()
							  ,GETDATE()
							  ,@CommunityMemberID
							  )
						END
				END
			    ELSE
				    BEGIN
					UPDATE dbo.CommunityGroupMaster
			      	   SET
			      		  GroupName = @GroupName,
			      		  ModifiedDate = GETDATE(),
			      		  ModifiedBy = @UserID,
			      		  GroupDescription = @Description,
			      		  CommunityClientID = @CommunityClientID
			      	   Where
			      		 CommunityGroupID = @CommunityGroupID						  
				END

				DELETE FROM CommunityEnableModuleTxn 
					WHERE CommunityGroupID = @CommunityGroupID

			    IF(@ModuleIds IS NOT NULL)
				BEGIN
					INSERT INTO @tblModule(tempModule)
					SELECT [Value] FROM String_Split(@ModuleIds, ',');
					
					
					
					INSERT INTO CommunityEnableModuleTxn
					(
					 CommunityModuleMasterID,
					 CommunityGroupID,
					 CreatedDate
					 )
					SELECT tempModule,@CommunityGroupID,GETDATE()
					FROM @tblModule
				END	

				IF(@FileContent IS NOT NULL)
				BEGIN
				  IF NOT EXISTS( SELECT 1 FROM CommunityGroupConfiguration WITH(NOLOCK) 
				WHERE CommunityGroupID = @CommunityGroupID)
				BEGIN
				    INSERT INTO CommunityGroupConfiguration
						      (CommunityGroupID,
							   GroupImage,
							   FileName,
							   FileExtension,
							   FileType,
							   MaxMember)
						 VALUES
							  (@CommunityGroupID,
							   @FileContent,
							   @FileName,
							   @FileExtension,
                               @FileType,
							   50)
                END
				ELSE
				BEGIN
				    UPDATE CommunityGroupConfiguration
					   SET
					      GroupImage = @FileContent,
					      FileName = @FileName,
					      FileExtension = @FileExtension,
					      FileType = @FileType
					   Where
					     CommunityGroupID = @CommunityGroupID
				END	
				END
			    IF NOT EXISTS( SELECT 1 FROM CommunityMemberGroup WITH(NOLOCK) 
				WHERE CommunityGroupID = @CommunityGroupID 
					AND CommunityMemberID = @CommunityMemberID)
				BEGIN
					INSERT INTO CommunityMemberGroup
						(CommunityGroupID,
						 CommunityMemberID,
						JoinedDate,
						RemovedDate,
						AddedBy,	
						IsActive)
					VALUES
					 (@CommunityGroupID,
					  @CommunityMemberID,
					  GetDate(),
					  GetDate(),
					  @CommunityMemberID,
					  1)
				END
		    ELSE
				BEGIN
					UPDATE CommunityMemberGroup 
					SET
						IsActive = 1,
						JoinedDate = GetDate()
					WHERE CommunityGroupID = @CommunityGroupID
						AND CommunityMemberID = @CommunityMemberID
				END

		   SELECT 1; 
         
		 END TRY
         BEGIN CATCH
           SELECT 0;
             EXEC uspErrorHandling;
         END CATCH;
         SET NOCOUNT OFF;
     END;

GO

