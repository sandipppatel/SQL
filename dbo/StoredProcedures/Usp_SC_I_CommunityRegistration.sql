
CREATE PROCEDURE[Usp_SC_I_CommunityRegistration]
-- =============================================
-- Author		: Aravindhan
-- Create date	: 12-Dec-2022
-- Description	: Registers Community
-- Revise History : 
-- exec [Usp_SC_I_CommunityRegistration 'Raj','Test','raj@msp.com','4bK3JTirSSouTt5b+wyd3A=='
-- Revise History : Added script for candidateMapping entry by Aravindhan on 10-May-2023
-- Revise History : Added parameter "@TalentChannelID"  for candidateMappingTxn table  by Aravindhan on 15-May-2023
-- =============================================
@FirstName VARCHAR(100) = NULL, 
@LastName VARCHAR(100) = NULL,
@Email VARCHAR(100) = NULL,
@Password VARCHAR(100) = NULL,
@CommunityClientName VARCHAR(250) = NULL,
@CommunityRoleIds VARCHAR(250) = NULL,
@PasswordHashEncoded NVARCHAR(4000) = NULL,
@Salt AS VARBINARY(32) = NULL,
@CandidateID INT = 0,
@TalentChannelID INT = 0
AS
     BEGIN
         SET NOCOUNT ON;
         BEGIN TRY
			 DECLARE
				 @CommunityClientID INT=0				
				,@TenantMasterID INT=11 -- 11=SourceConnect -- check this value based on database into staging,producation with tenantmaster table			
				,@IsActive BIT=1				 
				,@CompanyID INT=1
				,@RandomNumber INT=0 
				,@Name VARCHAR(100)=NULL
				,@CommunityMemberID INT= 0
				,@CommunityTypeID INT = 1
				,@CommunityRoleID INT = 6 -- Member

		        DECLARE @tblRole AS TABLE
				(ID INT IDENTITY(1, 1),
					tempRole INT
				);
   
                INSERT INTO @tblRole(tempRole)
                SELECT [Value] FROM String_Split(@CommunityRoleIds, ',');       

				Select @Name =Concat(@FirstName,' ',@LastName)

			 SELECT @RandomNumber = CAST(RAND()*1000000 AS INT) ;

			 IF(@CommunityClientName IS NOT NULL)
				 BEGIN
					SELECT @CommunityClientID = CommunityClientID from CommunityClient CC WITH (NOLOCK)where CC.CommunityClientName = @CommunityClientName
				 END
			 IF NOT EXISTS (SELECT 1 FROM CommunityMemberMaster WITH (NOLOCK) WHERE Email = @Email)
				BEGIN
					INSERT INTO [CommunityMemberMaster](
						[Email]
						,[Password]
						,[CommunityMemberTypeID]
						,[RegisteredDate]
						,[JSEmail]
						,[TenantMasterId]
						,[WantToAttendInterviewTraining]
						,[WantToIsAttendIUTraining]
						,PasswordHashEncoded
						,Salt
						)
					 VALUES
						 (@Email,
						  @Password,
						  @CommunityTypeID,
						  GETDATE(),
						  NULL,
						  @TenantMasterID,
						  NULL,
						  NULL,
						  @PasswordHashEncoded,
						  @Salt
						 );
							SET @CommunityMemberID = IDENT_CURRENT('CommunityMemberMaster');
						
							IF @CommunityMemberID > 0
								BEGIN

									INSERT INTO [dbo].[CommunityClientMemberTxn]
									(
									CommunityMemberID,
									CommunityClientID
									)
								 VALUES
									(@CommunityMemberID,
									@CommunityClientID
									)

									INSERT INTO CommunityMemberProfile(
									CommunityMemberID
									,FirstName
									,LastName
									,CreatedDate
									,ModifiedDate
									--,PhoneNo
									)
								VALUES(
									@CommunityMemberID
									,@FirstName
									,@LastName
									,GETDATE()
									,NULL
									--,@Phone
									);

									INSERT INTO CommunityMemberActivation(
									[CommunityMemberID]
									,[IsActive]
									,[ActivationDate]
									,[DeactivationDate]
									,[CommunityMemberRegistrationID]
									)
								VALUES(
									@CommunityMemberID,
									1,
									GETDATE(),
									NULL,
									NULL
									);

								IF(@CommunityRoleIds IS NOT NULL)
				                                      BEGIN											
									INSERT INTO CommunityMemberRoleTxn(
				                                   [CommunityMemberID]
				                                   ,[CommunityRoleID]
				                                   ,[CreatedDate]
				                                   ,[Description]
				                                   ,IsApproved
				                                   ,CommunityClientID
				                                   )
				                     	SELECT 
									    @CommunityMemberID,
										tempRole,
										GETDATE(),
										'',
										1,
										@CommunityClientID
				                                    FROM @tblRole 
								 END
								 ELSE
								  BEGIN											
									IF(@CommunityRoleID IS NOT NULL AND @CommunityRoleID>0 )
									BEGIN
										INSERT INTO CommunityMemberRoleTxn(
											[CommunityMemberID]
											,[CommunityRoleID]
											,[CreatedDate]
											,[Description]
											,IsApproved
											,CommunityClientID
											)
										 VALUES(
											@CommunityMemberID
											,@CommunityRoleID --Member
											,GETDATE()
											,''
											,1
											,@CommunityClientID
											)
									 END
								 END	
								 													
								 
									INSERT INTO CommunityMemberConfiguration(
									CommunityMemberID
									,HideDeclinedEvents
									,NotifyOnEventInvitation
									)
								 VALUES(
									@CommunityMemberID
									,0
									,1
									)	

								 IF @CandidateID > 0
								 BEGIN
								 INSERT INTO CandidateCommunityMappingTxn(
								 CommunityMemberID,
								 CandidateID,
								 TalentChannelID)
								 VALUES(
								 @CommunityMemberID,
								 @CandidateID,
								 @TalentChannelID)
								 END

								END											
				END
								
	   		  BEGIN       
	                  IF NOT EXISTS( SELECT 1 FROM CommunityAppVerification WITH (NOLOCK) 
						  WHERE CommunityMemberId = @CommunityMemberID)
							BEGIN
								INSERT INTO [dbo].[CommunityAppVerification]
							   ([EmailCode]
							   ,[CommunityMemberId]
							   ,[IsVerify]
							   ,[VerificationDate]
							   ,[EntryDate])
							  -- ,[IsAgreeTermAndPrivacy])
						 VALUES
							   (@RandomNumber
							   ,@CommunityMemberID
							   ,0
							   ,null
							   ,GETDATE())
							 --  ,@IsAgreeTermAndPrivacy)
							END 
						ELSE
							BEGIN
								UPDATE CommunityAppVerification SET IsVerify=1 WHERE CommunityMemberId=@CommunityMemberID
							END
	             END



			  SELECT @CommunityMemberID;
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

