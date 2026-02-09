
CREATE PROCEDURE[dbo].[Usp_SC_U_ManageMember]
-- =============================================
-- Author		:vishakha thorave
-- Create date	:02/24/2022
-- Description	:Insert Multiple Member for Scource Connect Manage your Team Page
-- =============================================
@ClientID  INT=0,
@ClientMemberTypeId INT= 0,
@UserID INT= 0,
@FirstName VARCHAR(100) = NULL, 
@LastName VARCHAR(100) = NULL,
@Email VARCHAR(100) = NULL,
@SelectedRoles     VARCHAR(1000) = NULL,
@HiringManagerMasterID  INT= 0,
@CommunityMemberID INT= 0,
@OldEmail VARCHAR(100) = NULL,
@NewUser int =0
AS
     BEGIN
         SET NOCOUNT ON;
         BEGIN TRY

			DECLARE @CompanyID INT=1
			DECLARE @PWd VARCHAR(100)=NULL;

			--set default password
			SELECT @PWd=[dbo].[udf_EncryDecry]('Rangam@123',1)
			
			DECLARE @StartDate DATE= '2016-01-01'
			,@EndDate DATE= '2100-12-31'

		DECLARE @CommunityTypeID INT=2 -- 2=Employeer and 1=Admin
			,@CommunityRoleID INT=1 --	1=Admin 
			,@ClientAccountTypeID INT= 1			
			,@ClientTypeID INT = 1 -- 1=organization, 2=university
		
		DECLARE @CompanyUserTypeID INT = 0
			,@CommunityClientID INT=0
			--,@CommunityMemberID INT=0 
			,@TenantMasterID INT=11 -- 11=SourceConnect -- check this value based on database into staging,producation with tenantmaster table
			,@CityID INT=0
			,@StateID INT=0			
			,@IsActive BIT=1
			,@IsRemote BIT=0
			,@IsCallScriptEnabled BIT = 0
			,@IsEligibleForIncentive BIT= 0
			,@IsTwoStepEnable BIT=0
			,@LocationID INT= 1
			,@ClientHiringManagerID INT=0

			--set email body
			DECLARE @EmailBody VARCHAR(MAX)=NULL
            SELECT @EmailBody=TemplateFile FROM TemplateMaster WITH (NOLOCK) WHERE TemplateID = 86
            
			--set url
			DECLARE @Url VARCHAR(250)=NULL
			SELECT @Url=URLName+'/community#commLoginDiv' FROM WebsiteURL WITH (NOLOCK) WHERE URLID = 6

			  DECLARE @tblRole AS TABLE
             (ID       INT IDENTITY(1, 1),
              tempRole INT
             );
   
             INSERT INTO @tblRole(tempRole)
                    SELECT [Value]
                    FROM String_Split(@SelectedRoles, ',');
       
             BEGIN TRANSACTION;
             DELETE FROM [dbo].[CommunityMemberRoleTxn]
             WHERE 
			 --CommunityRoleID NOT IN
    --         (
    --             SELECT DATA
    --             FROM SPLIT(@SelectedRoles, ',')
    --         ) AND
			  CommunityMemberID = @CommunityMemberID
             AND CommunityRoleID <> 1;
             COMMIT TRANSACTION;
             
			IF @ClientID > 0
                BEGIN
                    
					DECLARE @ClientName VARCHAR(100)=NULL
					SELECT @CommunityClientID=CommunityClientID,
							@ClientName=CM.ClientName 
						FROM CommunityClient CC WITH(NOLOCK) 
						INNER JOIN ClientMaster CM WITH(NOLOCK) 
							ON CM.ClientID=CC.ClientID
					WHERE CC.ClientID = @ClientID;

					IF EXISTS (SELECT 1 FROM @tblRole WHERE tempRole IN (3,9))
					BEGIN
						IF NOT EXISTS (SELECT 1 FROM ClientHiringManagerMaster WITH (NOLOCK) WHERE  Email = @OldEmail)
										BEGIN
											INSERT INTO ClientHiringManagerMaster(
												ClientHiringManagerName
												,ClientID
												,Email
												,Phone
												,CreatedDate
												,CreatedBy
												,CompanyID
												)
											VALUES(
												 Concat(@FirstName,' ',@LastName)
												,@ClientID
												,@Email
												,NULL
												,GETDATE()
												,@UserID
												,@CompanyID)

											SET @ClientHiringManagerID= IDENT_CURRENT('ClientHiringManagerMaster');
										END
									ELSE
									    BEGIN
											SELECT @ClientHiringManagerID=ClientHiringManagerID FROM ClientHiringManagerMaster WITH (NOLOCK) WHERE Email = @OldEmail AND ClientID = @ClientID

											UPDATE ClientHiringManagerMaster
                                               SET
                                                   ClientHiringManagerName = Concat(@FirstName,' ',@LastName),
                                                   Email = @Email
												WHERE Email = @OldEmail;
										END
																		
								
						IF EXISTS (SELECT 1 FROM UserMaster UM WITH (NOLOCK) WHERE UserID=@UserID)
							BEGIN											
								UPDATE [dbo].UserMaster
											SET UserEmail = @Email
											,DisplayUserName = Concat(@FirstName,' ',@LastName)
									WHERE UserID=@UserID
							END

							ELSE
							   BEGIN
								IF(LEN(@PWd)>0)
								BEGIN 
								  INSERT INTO [dbo].UserMaster(
													UserEmail
													,Password
													,LocationID
													,RoleID
													,IsActive
													,IsRemote
													,DisplayUserName
													,WorkPhone
													,Extension
													,CompanyID
													,IsCallScriptEnabled
													,CellPhone
													,CityID
													,StateID
													,CreatedDate
													,ModifiedDate
													,LinkedInProfile
													,PositionGroupMasterID
													,IsTwoStepEnable
													,JobTitleID)
												 VALUES(
													  @Email,
													  @Pwd,
													  @LocationID,--fix value
													  13,--fix value
													  @IsActive,--fix value
													  @IsRemote,--fix value
													  Concat(@FirstName,' ',@LastName),
													  NULL,
													  NULL,
													  @CompanyID,--fix value
													  @IsCallScriptEnabled,--fix value
													  NULL,
													  NULL,
													  NULL,
													  GETDATE(),
													  NULL,
													  NULL,
													  NULL,
													  @IsTwoStepEnable,--fix value
													  NULL												
												 );
								   SET @UserID  = IDENT_CURRENT('UserMaster');
									SET @NewUser = 1;		
											--IF(@CompanyUserTypeID = 2 AND @UserID >0)
						           IF(@UserID >0)
														BEGIN
															IF NOT EXISTS( SELECT 1 FROM ClientUserTxn WITH (NOLOCK) WHERE ClientID = @ClientID AND UserID = @UserID )
																BEGIN
																	 
																	IF @ClientHiringManagerID=0
																		BEGIN
																			SET @ClientHiringManagerID=NULL
																		END
																	INSERT INTO ClientUserTxn
																	(ClientID
																	,UserID
																	,ClientHiringManagerID
																	 )
																	VALUES(
																	@ClientID
																	,@UserID
																	,@ClientHiringManagerID
																	)	
																	
																	EXEC  usp_SC_IU_Employer_UserPermission  @ClientID=@ClientID      
																END
															IF NOT EXISTS(SELECT 1 FROM UserActiveTo WITH (NOLOCK) WHERE UserID = @UserID AND @IsActive = 0)
																BEGIN
																	INSERT INTO UserActiveTo(
																		UserActiveToDate
																		,UserID
																		,CompanyID
																		)
																	VALUES(
																		GETDATE()
																		,@UserID
																		,@CompanyID
																		)
																 END

														END
								 END
							    END
											

						IF EXISTS( SELECT 1 FROM CommunityMemberMaster WITH (NOLOCK) WHERE CommunityMemberID = @CommunityMemberID)
							BEGIN
								UPDATE [CommunityMemberMaster]
									SET Email = @Email
									WHERE CommunityMemberID = @CommunityMemberID;

								UPDATE CommunityMemberProfile
									SET FirstName = @FirstName
										,LastName = @LastName
										,ModifiedDate = GETDATE()
								WHERE CommunityMemberID = @CommunityMemberID;	
							IF @NewUser > 0
								BEGIN
				                   INSERT INTO UserCommunityMappingTxn(
								     CommunityMemberID
									 ,UserID
							          )
									  VALUES(
								     @CommunityMemberID
								    ,@UserID
								   )
								END							
							END
					END
					ELSE
						BEGIN
							--update hiring manaher
							UPDATE ClientHiringManagerMaster
								SET
                                ClientHiringManagerName = Concat(@FirstName,' ',@LastName),
                                Email = @Email
							WHERE ClientHiringManagerID = @HiringManagerMasterID;

							--update user master
							UPDATE [dbo].UserMaster
								SET UserEmail = @Email
								,DisplayUserName = Concat(@FirstName,' ',@LastName)
							WHERE UserID=@UserID
							
							--update member profile
							UPDATE [CommunityMemberMaster]
								SET Email = @Email
							WHERE CommunityMemberID = @CommunityMemberID;

							--update member profile details
							UPDATE CommunityMemberProfile
								SET FirstName = @FirstName
									,LastName = @LastName
									,ModifiedDate = GETDATE()
							WHERE CommunityMemberID = @CommunityMemberID;
						END
												 
					
							
					INSERT INTO CommunityMemberRoleTxn(
						[CommunityMemberID]
						,[CommunityRoleID]
						,[CreatedDate]
						,[Description]
						,IsApproved
						,CommunityClientID
						)
					SELECT @CommunityMemberID,tempRole,GETDATE(),'',1,@CommunityClientID
					FROM @tblRole where  tempRole<> 1
									
				
					IF @CommunityMemberID>0
					BEGIN
						DECLARE @EmailToCandidateID INT= 0;
						DECLARE @EmailBodyReplace VARCHAR(MAX)=NULL
						SET @EmailBodyReplace =@EmailBody
														
						SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#CommAdmin#',CONCAT(@FirstName,' ',@LastName))
						SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#ClientName#',ISNULL(@ClientName,''))
						SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#Email#', ISNULL(@Email,''));
						SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#Url#',ISNULL(@Url,''))                                                        
														
                             
						INSERT INTO dbo.EmailToCandidate
							(FromEmailID,
							EmailTo,
							EmailSubject,
							EmailBody,
							EmailSentDate,
							EmailSentTypeID,
							UserTypeID,
							UserID
							)
						VALUES
								(1, --
								@Email,
								'Welcome to SourceConnect',
								@EmailBodyReplace,
								GETDATE(),
								9, -- community mail
								2, -- candidate 										
								1
								);
						SET @EmailToCandidateID = IDENT_CURRENT('EmailToCandidate');
						IF @EmailToCandidateID <> 0
							BEGIN
								EXEC usp_IU_Replica_EmailToCandidate @EmailToCandidateID;
							END
					END
				END
             SELECT 1;
         END TRY
         BEGIN CATCH
             SELECT 0;
             IF @@TRANCOUNT > 0
                 ROLLBACK TRANSACTION;
             EXEC uspErrorHandling;
         END CATCH;
         SET NOCOUNT OFF;
     END;

GO

