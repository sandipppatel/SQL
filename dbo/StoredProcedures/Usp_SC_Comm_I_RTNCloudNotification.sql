
CREATE PROCEDURE [Usp_SC_Comm_I_RTNCloudNotification]
-- =======================================================
-- Author		: Haresh Kyada
-- Create date	: 19 JAN 2023
-- Description	: Add Notification
-- exec Usp_SC_Comm_I_RTNCloudNotification 9310,3629,5,0,0,0,0,0,0

-- Revised History:
--  Name : Sunil Patel
--	Date : 10th March 2023
--	DESC : Add notification for chat report 
-- =======================================================
	-- Add the parameters for the stored procedure here
	@CommunityMemberID INT = 0 -- login member 
	,@CommunityClientID INT = 0	-- community client 
	,@NotificationID	INT=0 -- requered notification type	
	,@CommunityEventID INT = 0 -- event id is required when notification is event related	
	,@EventIsApproved BIT=0 -- when event request approve or decline pass status
	,@EventStatusID INT=0 --if participent is chnage the request event status like accept/decline/tentative
	,@RequestRoleID INT=0 -- when someone request for role than pass this roleID or -- Community Role ID When member role chnage by admin or moderator.
	,@PostID INT=0 -- when someone like or comment on post than pass this
	,@MentorshipRequestID INT=0 --when member request for mentorship 
	,@ChatReceiverMemberID AS INT = 0
	,@CommunityGroupID INT=0 -- group id for when suspend,ban member from group
	,@ReportMemberTxnID INT=0 -- When Admin ban or suspend member from group
	,@ActionID INT=0 -- ID Of each action - event or role request,assignment
	,@CommunityReportPostID INT=NULL
	,@IsModerator bit = 0
AS
BEGIN	
	BEGIN TRY
       SET NOCOUNT ON;
				DECLARE @CreatedBy INT=0
				DECLARE @TableInfo as Table(CommunityMemberID INT,CommunityClientID INT)					
						
						
								
				IF(@NotificationID=0)
					BEGIN
						select 0
						
					END
				ELSE IF(@NotificationID=3)--Event Cancellation
					BEGIN
						--Event calcellation Notification to Event Participants.
						SELECT @CreatedBy=CreatedBy,@CommunityClientID=CommunityClientID FROM CommunityEventMaster WITH(NOLOCK) 
						WHERE CommunityEventID=@CommunityEventID 
						
						select @CommunityGroupID=CommunityGroupID from CommunityEventMaster where CommunityEventID = @CommunityEventID 
						;WITH CTE (CommunityMemberID)
						AS
						(
							SELECT CEP.CommunityMemberID 
							FROM CommunityEventParticipant CEP WITH (NOLOCK)
							WHERE CEP.CommunityEventID = @CommunityEventID 
							--and CEP.EventStatusID NOT IN(1,3) 
							and CommunityMemberID <> @CreatedBy
						)
						INSERT INTO @TableInfo(CommunityMemberID)
						SELECT T1.CommunityMemberID
						FROM CTE T1 WHERE CommunityMemberid != @CommunityMemberID;

						INSERT INTO  [dbo].[RTNCloudNotification]
							(
							[CommunityMemberID],	
							[ParticipantID],			 
							[CommunityEventID],
							[EventStatusID],
							[NotificationRequestDateTime],
							[CommunityGroupID],
							[NotificationID],
							[CommunityClientID]
							)
							SELECT	T.CommunityMemberID,@CreatedBy,@CommunityEventID,3,GETDATE(),@CommunityGroupID,@NotificationID,@CommunityClientID
							FROM @TableInfo T 
						SELECT STUFF((SELECT CONCAT(',', CommunityMemberID)
						FROM @TableInfo 
						FOR XML PATH('')), 1, 1, '')
					END
				ELSE IF(@NotificationID=2)--event participent is accept/decline/undecided
					BEGIN
						--on event rejection send notification to event owner.
						SELECT @CreatedBy=CreatedBy FROM CommunityEventMaster WITH(NOLOCK) WHERE CommunityEventID=@CommunityEventID 
						INSERT INTO [dbo].[RTNCloudNotification]
								 ([CommunityMemberID],
								  [ParticipantID],
								  [CommunityEventID],
								  [EventStatusID],
								  [CommunityClientID],
								  [CommunityRoleID],
								  [CommunityRequestID],
								  [NotificationRequestDateTime],
								  [NotificationID],
								  [EventParticipantStatus],
								  [IsRead]
								 )
								 VALUES
								 (@CreatedBy,
								  @CommunityMemberID,
								  @CommunityEventID,
								  NULL,
								  @CommunityClientID,
								  NULL,
								  NULL,
								  GETDATE(),
								  @NotificationID,
								  @EventStatusID,
								  0
								 );
						SELECT LTRIM(RTRIM(STR(@CreatedBy)))
					END
				ELSE IF(@NotificationID=5) -- when someone register as member in community send notification to all member. 
					BEGIN
						--send notificatin for welcome to community to all community member
						;WITH CTE(CommunityClientID,CommunityMemberID) AS( --- get member of same community
                         SELECT c1.CommunityClientID,c1.CommunityMemberID
                         FROM CommunityClientMemberTxn c1 WITH (NOLOCK)
						 INNER JOIN CommunityClientMemberTxn C2 WITH (NOLOCK) 
							ON c1.CommunityClientID = c2.CommunityClientID
                         INNER JOIN CommunityMemberActivation CMA WITH (NOLOCK) 
							ON CMA.CommunityMemberID = c1.CommunityMemberID
                         WHERE C2.CommunityMemberID = @CommunityMemberID AND CMA.IsActive = 1)
                          
						INSERT INTO @TableInfo(CommunityMemberID,CommunityClientID)
						SELECT T1.CommunityMemberID,T1.CommunityClientID
						FROM CTE T1	
							
						INSERT INTO [dbo].[RTNCloudNotification]
                        ([CommunityMemberID],
                         [ParticipantID],
                         [CommunityClientID],
                         [NotificationRequestDateTime],
                         [NotificationID]
                        )
                        SELECT T1.CommunityMemberID,
                        @CommunityMemberID,
                        T1.CommunityClientID,
                        GETDATE(),
                        @NotificationID
                        FROM @TableInfo T1;

						SELECT STUFF((SELECT CONCAT(',', CommunityMemberID)
						FROM @TableInfo 
						FOR XML PATH('')), 1, 1, '')

					END
				ELSE IF (@NotificationID=8)-- Role Request
					BEGIN
						
						--;WITH CTE(CommunityMemberID,CommunityClientID) AS
						--	(SELECT c1.CommunityMemberID,c1.CommunityClientID 
						--	FROM CommunityMemberRoleTxn CMR 
						--	INNER JOIN CommunityClientMemberTxn c1 WITH(NOLOCK) 
						--		ON C1.CommunityMemberID = CMR.CommunityMemberID
						--	INNER JOIN CommunityClientMemberTxn C2 WITH(NOLOCK) 
						--		ON c1.CommunityClientID = c2.CommunityClientID
						--	WHERE  C2.CommunityMemberID = @CommunityMemberID and CMR.CommunityRoleID = 1 and CMR.IsApproved = 1
						--		AND CMR.CommunityClientID = @CommunityClientID
						--)	
						--INSERT INTO @TableInfo(CommunityMemberID,CommunityClientID)
						--SELECT T1.CommunityMemberID,T1.CommunityClientID
						--FROM CTE T1	
						
						;WITH CTE(CommunityMemberID,CommunityClientID) 
						AS(
							SELECT distinct
							CMM.CommunityMemberID,
							CCMT.CommunityClientID 
							FROM CommunityClientMemberTxn CCMT WITH(NOLOCK) 
						INNER JOIN CommunityMemberMaster CMM WITH(NOLOCK) 
							ON CMM.CommunityMemberID = CCMT.CommunityMemberID
						INNER JOIN CommunityGroupMemberRoleTxn CMRT WITH(NOLOCK) 
							ON CMM.CommunityMemberID = CMRT.CommunityMemberID
						INNER JOIN CommunityRoleMaster CRM WITH(NOLOCK) 
							ON CRM.CommunityRoleID = CMRT.CommunityRoleID
						WHERE CCMT.CommunityClientID= @CommunityClientID 
						and CMRT.CommunityGroupID =  @CommunityGroupID
						and crm.CommunityRoleID in (1,14) 
						AND CMRT.IsApproved = 1)	 									 									
						INSERT INTO @TableInfo(CommunityMemberID,CommunityClientID)
						SELECT T1.CommunityMemberID,T1.CommunityClientID
						FROM CTE T1 where CommunityMemberid != @CommunityMemberID;				
						
						INSERT INTO [dbo].[RTNCloudNotification]
						(
						    [CommunityMemberID],
						    [ParticipantID],
						    [CommunityClientID],
							[CommunityGroupID],
						    [CommunityRoleID],
						    [NotificationRequestDateTime],
						    [NotificationID]
						)
						SELECT T1.CommunityMemberID,@CommunityMemberID,T1.CommunityClientID,@CommunityGroupID,@RequestRoleID,GETDATE(),@NotificationID
						FROM @TableInfo T1

						SELECT STUFF((SELECT CONCAT(',', CommunityMemberID)
						FROM @TableInfo 
						FOR XML PATH('')), 1, 1, '')
					END
				--ELSE IF (@NotificationID = 67)
			 --   --ELSE IF (@NotificationID = 8 AND @IsModrator = 1 )-- Role Request for Modrator
				--	BEGIN																				
				--		INSERT INTO [dbo].[RTNCloudNotification]
				--		(
				--		    [CommunityMemberID],
				--		    [ParticipantID],
				--		    [CommunityClientID],
				--			[CommunityGroupID],
				--		    [CommunityRoleID],
				--		    [NotificationRequestDateTime],
				--		    [NotificationID]
				--		)
				--		VALUES(
				--			@CommunityMemberID,
				--			@ChatReceiverMemberID,
				--			@CommunityClientID,
				--			@CommunityGroupID,
				--			@RequestRoleID,							
				--			GETDATE(),
				--			8);	
				--	END
				
				ELSE IF(@NotificationID=10)--Event Request
					BEGIN	
						--;WITH CTE(CommunityMemberID,CommunityClientID) 
						--	AS(SELECT CMM.CommunityMemberID,CCMT.CommunityClientID 
						--	FROM CommunityClientMemberTxn CCMT WITH(NOLOCK) 
						--	INNER JOIN CommunityMemberMaster CMM WITH(NOLOCK) 
						--		ON CMM.CommunityMemberID = CCMT.CommunityMemberID
						--	INNER JOIN CommunityMemberRoleTxn CMRT WITH(NOLOCK) 
						--		ON CMM.CommunityMemberID = CMRT.CommunityMemberID
						--			AND CMRT.CommunityClientID = CCMT.CommunityClientID
						--	INNER JOIN CommunityRoleMaster CRM WITH(NOLOCK) 
						--		ON CRM.CommunityRoleID = CMRT.CommunityRoleID
						--	WHERE CCMT.CommunityClientID= @CommunityClientID and crm.CommunityRoleID in (1,2)
						--	 AND CMRT.IsApproved = 1 
						--	)	
							
						;WITH CTE(CommunityMemberID,CommunityClientID) 
						AS(
							SELECT distinct
							CMM.CommunityMemberID,
							CCMT.CommunityClientID 
							FROM CommunityClientMemberTxn CCMT WITH(NOLOCK) 
						INNER JOIN CommunityMemberMaster CMM WITH(NOLOCK) 
							ON CMM.CommunityMemberID = CCMT.CommunityMemberID
						INNER JOIN CommunityGroupMemberRoleTxn CMRT WITH(NOLOCK) 
							ON CMM.CommunityMemberID = CMRT.CommunityMemberID
						INNER JOIN CommunityRoleMaster CRM WITH(NOLOCK) 
							ON CRM.CommunityRoleID = CMRT.CommunityRoleID
						WHERE CCMT.CommunityClientID= @CommunityClientID 
						and CMRT.CommunityGroupID =  @CommunityGroupID
						and crm.CommunityRoleID in (1,2,14) 
						AND CMRT.IsApproved = 1)	 									 									
						INSERT INTO @TableInfo(CommunityMemberID,CommunityClientID)
						SELECT T1.CommunityMemberID,T1.CommunityClientID
						FROM CTE T1 where CommunityMemberid != @CommunityMemberID;

						INSERT INTO [dbo].[RTNCloudNotification]
						(
							[CommunityMemberID], --/co.trainer
							[CommunityEventID],
							[CommunityGroupID],											
							[ParticipantID], --invitee
							[NotificationRequestDateTime],											
							[NotificationID],
							CommunityClientID								
						)			
						SELECT	T1.CommunityMemberID,@CommunityEventID,@CommunityGroupID,@CommunityMemberID,GETDATE(),@NotificationID,T1.CommunityClientID
						FROM @TableInfo T1 where CommunityMemberid != @CommunityMemberID;

						SELECT STUFF((SELECT CONCAT(',', CommunityMemberID)
						FROM @TableInfo 
						FOR XML PATH('')), 1, 1, '')
					END
				
				ELSE IF(@NotificationID=12) --aproved Event Notification To event Owner
					BEGIN
						SELECT @CreatedBy=CreatedBy FROM CommunityEventMaster WITH(NOLOCK) WHERE CommunityEventID=@CommunityEventID 
						IF(@EventIsApproved=1)
							BEGIN
								--add notification for participant to join event													
								INSERT INTO [dbo].[RTNCloudNotification](
									[CommunityMemberID],
									[CommunityEventID],			
									[ParticipantID],													
									[NotificationRequestDateTime],											
									[NotificationID],
									CommunityClientID,
									[CommunityGroupID]
								)
								SELECT CommunityMemberID,@CommunityEventID,@CreatedBy,GETDATE(),1,@CommunityClientID,@CommunityGroupID
								FROM CommunityEventParticipant WITH(NOLOCK)
								WHERE CommunityEventID=@CommunityEventID	
								
								SELECT STUFF((SELECT CONCAT(',', CommunityMemberID)
								FROM CommunityEventParticipant  WITH(NOLOCK)
								WHERE CommunityEventID=@CommunityEventID	
								FOR XML PATH('')), 1, 1, '')
								
								--approved event notification to event creator
								INSERT INTO [dbo].[RTNCloudNotification](
									[CommunityMemberID],
									[ParticipantID],
									[CommunityEventID],
									[CommunityClientID],			
									[NotificationRequestDateTime],											
									[NotificationID],
									[IsRead],
									[CommunityGroupID]									
									)
								VALUES(@CreatedBy,
									@CommunityMemberID,
									@CommunityEventID,
									@CommunityClientID,
									GETDATE(),
									@NotificationID,
									0,
									@CommunityGroupID
								);	 					 
							END
						
					END
				ELSE IF(@NotificationID=4)
							BEGIN
							SELECT @CreatedBy=CreatedBy FROM CommunityEventMaster WITH(NOLOCK) WHERE CommunityEventID=@CommunityEventID
								--on event rejection send notification to event owner.
								INSERT INTO [dbo].[RTNCloudNotification]
										 ([CommunityMemberID],
										  [ParticipantID],
										  [CommunityEventID],
										  [EventStatusID],
										  [CommunityClientID],
										  [CommunityRoleID],
										  [CommunityRequestID],
										  [NotificationRequestDateTime],
										  [NotificationID],
										  [EventParticipantStatus],
										  [IsRead],
										  [CommunityGroupID]
										 )
										 VALUES
										 (@CreatedBy,
										  @CommunityMemberID,
										  @CommunityEventID,
										  2,
										  @CommunityClientID,
										  NULL,
										  NULL,
										  GETDATE(),
										  @NotificationID,
										  NULL,
										  0,
										  @CommunityGroupID
										 );
								SELECT LTRIM(RTRIM(STR(@CreatedBy)))
							END
				ELSE IF(@NotificationID=13) --Mentorship request
					BEGIN
						SELECT @CreatedBy=MentorId
						FROM CommunityRequestDetail WITH(NOLOCK)
						WHERE CommunityRequestID=@MentorshipRequestID
						
						 --send mentorship request to mentor.
						INSERT INTO [dbo].[RTNCloudNotification](
							[CommunityMemberID],
							[ParticipantID],
							[CommunityClientID],			
							[NotificationRequestDateTime],											
							[NotificationID],
							[IsRead]									
							)
						VALUES(@CreatedBy,
							@CommunityMemberID,
							@CommunityClientID,
							GETDATE(),
							@NotificationID,
							0
						);	 				 
						 
					END
				--ELSE IF(@NotificationID=37 OR @NotificationID=37) --Someone like post in Group or Comment on Post
				--	BEGIN
				--		DECLARE @MessageDesc VARCHAR(255)=NULL
				--		SELECT @CreatedBy=PostedMemberID FROM Post WITH(NOLOCK) WHERE PostID=@PostID						
				--		INSERT INTO [dbo].[RTNCloudNotification]
				--				 ([CommunityMemberID],
				--				  [ParticipantID],
				--				  [CommunityEventID],
				--				  [EventStatusID],
				--				  [CommunityClientID],
				--				  [CommunityRoleID],
				--				  [CommunityRequestID],
				--				  [NotificationRequestDateTime],
				--				  [NotificationID],
				--				  [EventParticipantStatus],
				--				  [IsRead],
				--				  [PostID]
				--				 )
				--				 VALUES
				--				 (@CreatedBy,
				--				  @CommunityMemberID,
				--				  NULL,
				--				  NULL,
				--				  @CommunityClientID,
				--				  NULL,
				--				  NULL,
				--				  GETDATE(),
				--				  @NotificationID,
				--				  NULL,
				--				  0,
				--				  @PostID
				--				 );
				--		SELECT LTRIM(RTRIM(STR(@CreatedBy)))
				--	END								
				ELSE IF(@NotificationID=39) --Chat Notification
					BEGIN
						INSERT INTO [dbo].[RTNCloudNotification]
								 ([CommunityMemberID],
								  [ParticipantID],
								  [CommunityEventID],
								  [EventStatusID],
								  [CommunityClientID],
								  [CommunityRoleID],
								  [CommunityRequestID],
								  [NotificationRequestDateTime],
								  [NotificationID],
								  [EventParticipantStatus],
								  [IsRead],
								  [PostID]
								 )
								 VALUES
								 (@ChatReceiverMemberID,
								  @CommunityMemberID,
								  NULL,
								  NULL,
								  @CommunityClientID,
								  NULL,
								  NULL,
								  GETDATE(),
								  @NotificationID,
								  NULL,
								  0,
								  NULL
								 );
						SELECT LTRIM(RTRIM(STR(@ChatReceiverMemberID)))
					END
				ELSE IF(@NotificationID=35 OR @NotificationID=36  ) --suspend OR Ban Member from group Notification
					BEGIN
						IF(@ReportMemberTxnID=0)
							BEGIN
								SET @ReportMemberTxnID=NULL
							END
						INSERT INTO [dbo].[RTNCloudNotification]
								 ([CommunityMemberID],
								  [ParticipantID],
								  [CommunityClientID],
								  [NotificationRequestDateTime],
								  [NotificationID],
								  [IsRead],
								  [CommunityGroupID],
								  [ReportMemberTxnID]
								 )
								 VALUES
								 (@ChatReceiverMemberID,
								  @CommunityMemberID,
								  @CommunityClientID,
								  GETDATE(),
								  @NotificationID,
								  0,
								  @CommunityGroupID,
								  @ReportMemberTxnID
								 );
						SELECT LTRIM(RTRIM(STR(@ChatReceiverMemberID)))
					END
				ELSE IF(@NotificationID=40) --when member Role chnage by admin or moderator
					BEGIN
						INSERT INTO [dbo].[RTNCloudNotification]
								 ([CommunityMemberID],
								  [ParticipantID],
								  [CommunityEventID],
								  [EventStatusID],
								  [CommunityClientID],
								  [CommunityRoleID],
								  [CommunityGroupID],
								  [CommunityRequestID],
								  [NotificationRequestDateTime],
								  [NotificationID],
								  [EventParticipantStatus],
								  [IsRead],
								  [PostID]
								 )
								 VALUES
								 (@ChatReceiverMemberID,
								  @CommunityMemberID,
								  NULL,
								  NULL,
								  @CommunityClientID,
								  @RequestRoleID,
								  @CommunityGroupID,
								  NULL,
								  GETDATE(),
								  @NotificationID,
								  NULL,
								  0,
								  NULL
								 );
						SELECT LTRIM(RTRIM(STR(@ChatReceiverMemberID)))
					END	
				ELSE IF (@NotificationID=14 OR @NotificationID=41) --Role approved or role declined
					BEGIN

					--DECLARE @CommunityRoleID INT = 0;
					SET @RequestRoleID = (SELECT CommunityRoleID FROM CommunityGroupMemberRoleTxn  WITH (NOLOCK) WHERE CommunityGroupMemberRoleTxnID= @ActionID)

					 INSERT INTO [dbo].[RTNCloudNotification]
					 ([CommunityMemberID],
					  [CommunityClientID],
					  [CommunityRoleID],					 
					  [NotificationRequestDateTime],
					  [NotificationID],
					  [CommunityGroupID],
					  [ParticipantID])
					 VALUES
					 (@ChatReceiverMemberID,
					  @CommunityClientID,
					  @RequestRoleID,					 
					  GETDATE(),
					  @NotificationID,
					  @CommunityGroupID,
					  @CommunityMemberID				  
					 );
					--INSERT INTO [dbo].[RTNCloudNotification]
					--(
					--	[CommunityMemberID],
					--	[ParticipantID],
					--	[CommunityClientID],
					--	[CommunityRoleID],
					--	[NotificationRequestDateTime],
					--	[NotificationID]
					--)
					--SELECT @CommunityMemberID,@CommunityMemberID,@CommunityClientID,@RequestRoleID,GETDATE(),@NotificationID						

					SELECT LTRIM(RTRIM(STR(@ChatReceiverMemberID)))
				END
				ELSE IF(@NotificationID=45) -- when admin close community group send notification to all member. 
					BEGIN
						--send notificatin for close group to all community member
						;WITH CTE(CommunityClientID,CommunityMemberID) AS( --- get member of same community
        select 
						        G.CommunityClientID,
								MG.CommunityMemberID
						from CommunityMemberGroup MG with (nolock) inner join CommunityGroupMaster G with (nolock)
						on MG.CommunityGroupID = G.CommunityGroupID
						where  G.CommunityGroupID =@CommunityGroupID)
                          
						INSERT INTO @TableInfo(CommunityMemberID,CommunityClientID)
						SELECT T1.CommunityMemberID,T1.CommunityClientID
						FROM CTE T1	
							
						INSERT INTO [dbo].[RTNCloudNotification]
                        ([CommunityMemberID],
                         [ParticipantID],
                         [CommunityClientID],
                         [NotificationRequestDateTime],
                         [NotificationID],
						 [CommunityGroupID]
                        )
                        SELECT T1.CommunityMemberID,
                        @CommunityMemberID,
                        T1.CommunityClientID,
                        GETDATE(),
                       @NotificationID,
						@CommunityGroupID
                        FROM @TableInfo T1;

						SELECT STUFF((SELECT CONCAT(',', CommunityMemberID)
						FROM @TableInfo 
						FOR XML PATH('')), 1, 1, '')
					END						
				ELSE IF(@NotificationID=35 OR @NotificationID=36  ) --suspend OR Ban Member from group Notification
					BEGIN
						IF(@ReportMemberTxnID=0)
							BEGIN
								SET @ReportMemberTxnID=NULL
							END
						INSERT INTO [dbo].[RTNCloudNotification]
								 ([CommunityMemberID],
								  [ParticipantID],
								  [CommunityClientID],
								  [NotificationRequestDateTime],
								  [NotificationID],
								  [IsRead],
								  [CommunityGroupID],
								  [ReportMemberTxnID]
								 )
								 VALUES
								 (@ChatReceiverMemberID,
								  @CommunityMemberID,
								  @CommunityClientID,
								  GETDATE(),
								  @NotificationID,
								  0,
								  @CommunityGroupID,
								  @ReportMemberTxnID
								 );
						SELECT LTRIM(RTRIM(STR(@ChatReceiverMemberID)))
					END
				ELSE IF(@NotificationID=43) --Role Assignment
					BEGIN
						INSERT INTO [dbo].[RTNCloudNotification]
								 ([CommunityMemberID],
								  [ParticipantID],								
								  [EventStatusID],
								  [CommunityClientID],
								  [CommunityRoleID],
								  [CommunityGroupID],								 
								  [NotificationRequestDateTime],
								  [NotificationID]								 
								 )
								 VALUES
								 (@ChatReceiverMemberID,
								  @CommunityMemberID,
								  @EventStatusID,								  
								  @CommunityClientID,
								  @RequestRoleID,
								  @CommunityGroupID,							 
								  GETDATE(),
								  @NotificationID								 
								 );
						SELECT LTRIM(RTRIM(STR(@ChatReceiverMemberID)))
					END	
				ELSE IF(@NotificationID IN (46,47)) --Mentorship Accepted/Declined //Chat Reports Actions
					BEGIN
						INSERT INTO [dbo].[RTNCloudNotification]
								 ([CommunityMemberID],
								  [ParticipantID],
								  [CommunityClientID],
								  [NotificationRequestDateTime],
								  [NotificationID],
								  [CommunityGroupID],
								  [CommunityRoleID]								 
								 )
								 VALUES
								 (@ChatReceiverMemberID,
								  @CommunityMemberID,													  
								  @CommunityClientID,						 
								  GETDATE(),
								  @NotificationID
								  ,@CommunityGroupID
								  ,@RequestRoleID								 
								 );
						SELECT LTRIM(RTRIM(STR(@ChatReceiverMemberID)))
					END	
				ELSE IF(@NotificationID IN (52,53,54,55,56,57)) --Mentorship Accepted/Declined //Chat Reports Actions
					BEGIN
						INSERT INTO [dbo].[RTNCloudNotification]
								 ([CommunityMemberID],
								  [ParticipantID],
								  [CommunityClientID],
								  [NotificationRequestDateTime],
								  [NotificationID],
								  [CommunityGroupID]								 
								 )
								 VALUES
								 (@ChatReceiverMemberID,
								  @CommunityMemberID,													  
								  @CommunityClientID,						 
								  GETDATE(),
								  @NotificationID
								  ,@CommunityGroupID								 
								 );
						SELECT LTRIM(RTRIM(STR(@ChatReceiverMemberID)))
					END	
				ELSE IF(@NotificationID IN(48,71))--Report Member
					BEGIN	
						;WITH CTE(CommunityMemberID,CommunityClientID) 
						AS(
							SELECT distinct
							CMM.CommunityMemberID,
							CCMT.CommunityClientID 
							FROM CommunityClientMemberTxn CCMT WITH(NOLOCK) 
						INNER JOIN CommunityMemberMaster CMM WITH(NOLOCK) 
							ON CMM.CommunityMemberID = CCMT.CommunityMemberID
						INNER JOIN CommunityGroupMemberRoleTxn CMRT WITH(NOLOCK) 
							ON CMM.CommunityMemberID = CMRT.CommunityMemberID
						INNER JOIN CommunityRoleMaster CRM WITH(NOLOCK) 
							ON CRM.CommunityRoleID = CMRT.CommunityRoleID
						WHERE CCMT.CommunityClientID= @CommunityClientID 
						and CMRT.CommunityGroupID =  @CommunityGroupID
						and crm.CommunityRoleID in (1,14) 
						AND CMRT.IsApproved = 1)	 									 									
						INSERT INTO @TableInfo(CommunityMemberID,CommunityClientID)
						SELECT T1.CommunityMemberID,T1.CommunityClientID
						FROM CTE T1 where CommunityMemberid != @CommunityMemberID;

						INSERT INTO [dbo].[RTNCloudNotification]
						(
							[CommunityMemberID], --/co.trainer
							[CommunityEventID],	
							[CommunityGroupID],										
							[ParticipantID], --invitee
							[NotificationRequestDateTime],											
							[NotificationID],
							CommunityClientID,
							CommunityReportPostID,
							ReportMemberId								
						)			
						SELECT	T1.CommunityMemberID,@CommunityEventID,@CommunityGroupID, @CommunityMemberID,GETDATE(),@NotificationID,T1.CommunityClientID,@CommunityReportPostID,@ChatReceiverMemberID
						FROM @TableInfo T1 where CommunityMemberid != @CommunityMemberID;

						SELECT STUFF((SELECT CONCAT(',', CommunityMemberID)
						FROM @TableInfo 
						FOR XML PATH('')), 1, 1, '')
					END	
				ELSE IF(@NotificationID=50)--Report Post
					BEGIN	
						;WITH CTE(CommunityMemberID,CommunityClientID) 
							AS(SELECT CMM.CommunityMemberID,CCMT.CommunityClientID 
							FROM CommunityClientMemberTxn CCMT WITH(NOLOCK) 
							INNER JOIN CommunityMemberMaster CMM WITH(NOLOCK) 
								ON CMM.CommunityMemberID = CCMT.CommunityMemberID
							INNER JOIN CommunityMemberRoleTxn CMRT WITH(NOLOCK) 
								ON CMM.CommunityMemberID = CMRT.CommunityMemberID
									AND CMRT.CommunityClientID = CCMT.CommunityClientID
							INNER JOIN CommunityRoleMaster CRM WITH(NOLOCK) 
								ON CRM.CommunityRoleID = CMRT.CommunityRoleID
							WHERE CCMT.CommunityClientID= @CommunityClientID and crm.CommunityRoleID in (1,2) AND CMRT.IsApproved = 1 
							)		 									 			
						
						INSERT INTO @TableInfo(CommunityMemberID,CommunityClientID)
						SELECT T1.CommunityMemberID,T1.CommunityClientID
						FROM CTE T1 where CommunityMemberid != @CommunityMemberID;

						INSERT INTO [dbo].[RTNCloudNotification]
						(
							[CommunityMemberID], --/co.trainer
							[CommunityEventID],											
							[ParticipantID], --invitee
							[NotificationRequestDateTime],											
							[NotificationID],
							CommunityClientID,
							CommunityReportPostID,
							ReportMemberId								
						)			
						SELECT	T1.CommunityMemberID,@CommunityEventID,@CommunityMemberID,GETDATE(),@NotificationID,T1.CommunityClientID,@CommunityReportPostID,@ChatReceiverMemberID
						FROM @TableInfo T1 where CommunityMemberid != @CommunityMemberID;

						SELECT STUFF((SELECT CONCAT(',', CommunityMemberID)
						FROM @TableInfo 
						FOR XML PATH('')), 1, 1, '')
					END	
				ELSE IF(@NotificationID=59) --Mentorship Accepted/Declined //Chat Reports Actions
					BEGIN
							INSERT INTO [dbo].[RTNCloudNotification]
								(
									[CommunityMemberID], --/co.trainer
									[ParticipantID], --invitee
									[NotificationRequestDateTime],											
									[NotificationID],
									CommunityClientID,
									CommunityGroupID
									--CommunityReportPostID,
									--ReportMemberId,
									--ReportMemberTxnID								
								)
								VALUES
								 (@CommunityMemberID,
								  @ChatReceiverMemberID,
								  GETDATE(),	
								  @NotificationID,											  
								  @CommunityClientID
								  ,@CommunityGroupID	
								  --,@CommunityReportPostID
								  --,@ChatReceiverMemberID
								  --,@ReportMemberTxnID							 
								 );
						SELECT LTRIM(RTRIM(STR(@ChatReceiverMemberID)))
					END	
				ELSE IF(@NotificationID=60) --when member remove Role from group
					BEGIN
						--;WITH CTE(CommunityMemberID,CommunityClientID) AS
						--	(SELECT c1.CommunityMemberID,c1.CommunityClientID 
						--	FROM CommunityMemberRoleTxn CMR 
						--	INNER JOIN CommunityClientMemberTxn c1 WITH(NOLOCK) 
						--		ON C1.CommunityMemberID = CMR.CommunityMemberID
						--	INNER JOIN CommunityClientMemberTxn C2 WITH(NOLOCK) 
						--		ON c1.CommunityClientID = c2.CommunityClientID
						--	WHERE  C2.CommunityMemberID = @CommunityMemberID and CMR.CommunityRoleID = 1
						--	 and CMR.IsApproved = 1
						--		AND CMR.CommunityClientID = @CommunityClientID
						--)
						;WITH CTE(CommunityMemberID,CommunityClientID) 
						AS(
							SELECT distinct
							CMM.CommunityMemberID,
							CCMT.CommunityClientID 
							FROM CommunityClientMemberTxn CCMT WITH(NOLOCK) 
						INNER JOIN CommunityMemberMaster CMM WITH(NOLOCK) 
							ON CMM.CommunityMemberID = CCMT.CommunityMemberID
						INNER JOIN CommunityGroupMemberRoleTxn CMRT WITH(NOLOCK) 
							ON CMM.CommunityMemberID = CMRT.CommunityMemberID
						INNER JOIN CommunityRoleMaster CRM WITH(NOLOCK) 
							ON CRM.CommunityRoleID = CMRT.CommunityRoleID
						WHERE CCMT.CommunityClientID= @CommunityClientID 
						and CMRT.CommunityGroupID =  @CommunityGroupID
						and crm.CommunityRoleID in (1,14) 
						AND CMRT.IsApproved = 1)	
						INSERT INTO @TableInfo(CommunityMemberID,CommunityClientID)
						SELECT T1.CommunityMemberID,T1.CommunityClientID
						FROM CTE T1 where CommunityMemberid != @CommunityMemberID;				
						
						INSERT INTO [dbo].[RTNCloudNotification]
						(
						    [CommunityMemberID],
						    [ParticipantID],
						    [CommunityClientID],
						    [CommunityRoleID],
						    [NotificationRequestDateTime],
						    [NotificationID],
							[CommunityGroupID]
						)
						SELECT T1.CommunityMemberID,@CommunityMemberID,T1.CommunityClientID,@RequestRoleID,GETDATE(),@NotificationID,@CommunityGroupID
						FROM @TableInfo T1

						SELECT STUFF((SELECT CONCAT(',', CommunityMemberID)
						FROM @TableInfo 
						FOR XML PATH('')), 1, 1, '')
					END	
				ELSE IF(@NotificationID IN (61,62,63,64,65,66) ) --when member report and taken action by admin 
					BEGIN
						
						INSERT INTO [dbo].[RTNCloudNotification]
								 ([CommunityMemberID],
								  [ParticipantID],
								  [CommunityClientID],
								  [NotificationRequestDateTime],
								  [NotificationID],
								  [CommunityGroupID],
								  [CommunityRoleID]								 
								 )
								 VALUES
								 (@ChatReceiverMemberID,
								  @CommunityMemberID,													  
								  @CommunityClientID,						 
								  GETDATE(),
								  @NotificationID
								  ,@CommunityGroupID
								  ,@RequestRoleID								 
								 );
						SELECT LTRIM(RTRIM(STR(@ChatReceiverMemberID)))
					END	
					ELSE IF(@NotificationID IN (72) ) --when member report and taken action by admin 
					BEGIN
						
						INSERT INTO [dbo].[RTNCloudNotification]
								 ([CommunityMemberID],
								  [ParticipantID],
								  [CommunityClientID],
								  [NotificationRequestDateTime],
								  [NotificationID],
								  [CommunityGroupID]							 
								 )
								 VALUES
								 (
								  @CommunityMemberID,
								 @ChatReceiverMemberID,													  
								  @CommunityClientID,						 
								  GETDATE(),
								  @NotificationID
								  ,@CommunityGroupID								 
								 );
						SELECT LTRIM(RTRIM(STR(@ChatReceiverMemberID)))
					END	
					ELSE IF(@NotificationID IN (74)) --when member report and taken action by admin 
					BEGIN					
						INSERT INTO [dbo].[RTNCloudNotification]
								 ([CommunityMemberID],
								  [ParticipantID],
								  [CommunityClientID],
								  [NotificationRequestDateTime],
								  [NotificationID],
								  [CommunityGroupID]						 
								 )
								 VALUES
								 (
								  @CommunityMemberID,
								  @ChatReceiverMemberID,													  
								  @CommunityClientID,						 
								  GETDATE(),
								  @NotificationID,
								  @CommunityGroupID							  								 
								 );
						SELECT LTRIM(RTRIM(STR(@ChatReceiverMemberID)))
					END	
					ELSE IF(@NotificationID IN (73) ) --when member report and taken action by admin 
					BEGIN					
						INSERT INTO [dbo].[RTNCloudNotification]
								 ([CommunityMemberID],
								  [ParticipantID],
								  [CommunityClientID],
								  [NotificationRequestDateTime],
								  [NotificationID],
								  [CommunityGroupID],
								  [CommunityRoleID]							 
								 )
								 VALUES
								 (
								  @CommunityMemberID,
								  @ChatReceiverMemberID,													  
								  @CommunityClientID,						 
								  GETDATE(),
								  @NotificationID,
								  @CommunityGroupID,
								  @RequestRoleID								  								 
								 );
						SELECT LTRIM(RTRIM(STR(@ChatReceiverMemberID)))
					END
					ELSE IF(@NotificationID IN (37,38) ) --when member report and taken action by admin 
					BEGIN					
						INSERT INTO [dbo].[RTNCloudNotification]
								 ([CommunityMemberID],
								  [ParticipantID],
								  [CommunityClientID],
								  [NotificationRequestDateTime],
								  [NotificationID],
								  [CommunityGroupID]							 
								 )
								 VALUES
								 (
								  @CommunityMemberID,
								  @ChatReceiverMemberID,													  
								  @CommunityClientID,						 
								  GETDATE(),
								  @NotificationID,
								  @CommunityGroupID								  								 
								 );
						SELECT LTRIM(RTRIM(STR(@ChatReceiverMemberID)))
					END		
			END TRY
		BEGIN CATCH			
			EXEC uspErrorHandling;
		END CATCH;
END

GO

