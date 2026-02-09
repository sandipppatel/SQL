
CREATE PROCEDURE [Usp_SC_Comm_IU_EventRegistration]
-- =======================================================
-- Author		: Haresh Kyada
-- Create date	: 03 JAN 2023
-- Description	: Add Event / Update Event 
-- =======================================================
	-- Add the parameters for the stored procedure here
	@CommunityEventID INT = 0,
	@CommunityMemberID INT = 0,
	@CommunityClientID INT = 0,
	@EventTitle VARCHAR(50) = NULL, 
	@EventStartTime DATETIME = NULL,
	@EventEndTime DATETIME = NULL,
	@Location VARCHAR(150) = NULL,
	@LinkUrl VARCHAR(500) = NULL,
	@Description VARCHAR(1000) = NULL,
	@InvitedCommunityMemberID  VARCHAR(1000),
	@EventTypeMasterId	INT=0
	,@CommunityGroupID INT=0
	,@TimeZoneID INT=0
	,@Duration INT=0
AS
BEGIN	
	BEGIN TRY
       SET NOCOUNT ON;
		

		
		SET @EventStartTime = [DBO].[UDF_SC_ConvertLocalToESTByTimezoneId] (@TimeZoneID, 15, @EventStartTime);
		SET @EventEndTime = [DBO].[UDF_SC_ConvertLocalToESTByTimezoneId] (@TimeZoneID, 15, @EventEndTime);
		
			IF NOT EXISTS(SELECT 1 FROM CommunityEventMaster CEM WITH (NOLOCK) WHERE CommunityEventID = @CommunityEventID) 
				BEGIN									
					BEGIN TRANSACTION;
						INSERT INTO [dbo].[CommunityEventMaster]
						   (EventTitle
							,EventStartTime
							,EventEndTime
							,Location
							,IsApproved
							,CreatedBy
							,CreatedDate
							,Description
							,IsActive
							,CommunityClientID
							,EventTypeMasterId
							,CommunityGroupID
							,TimeZoneID
							,Duration
							,LinkUrl							
						   )
						VALUES
						   (@EventTitle
							,@EventStartTime
							,@EventEndTime
							,@Location
							,NULL
							,@CommunityMemberID
							,GETDATE()
							,@Description
							,1
							,@CommunityClientID
							,@EventTypeMasterId
							,@CommunityGroupID
							,@TimeZoneID
							,@Duration
							,@LinkUrl	
									  
						   )
						SET @CommunityEventID = IDENT_CURRENT('CommunityEventMaster')	

											

					COMMIT TRANSACTION;
				END
			ELSE 
				BEGIN
					BEGIN TRANSACTION;
						UPDATE [dbo].[CommunityEventMaster]
						   SET EventTitle=@EventTitle
							,EventStartTime=@EventStartTime
							,EventEndTime=@EventEndTime
							,Location=@Location							
							,ModifiedBy=@CommunityClientID
							,ModifiedDate=GETDATE()
							,Description=@Description
							,EventTypeMasterId=@EventTypeMasterId
							,TimeZoneID=@TimeZoneID
							,Duration=@Duration
							,LinkUrl=@LinkUrl				
						 WHERE CommunityEventID = @CommunityEventID 
					COMMIT TRANSACTION;				 			 
				END
			IF(@CommunityEventID>0)
				BEGIN
					BEGIN TRANSACTION;						
						--REMOVE participant from event
						DELETE FROM  [dbo].[CommunityEventParticipant] 				
							WHERE CommunityMemberID NOT IN  (SELECT DATA FROM SPLIT(@InvitedCommunityMemberID,',')) 
									AND CommunityEventID = @CommunityEventID 
									AND CommunityMemberID <> @CommunityMemberID					
						--add participant to event		
						
						INSERT INTO [dbo].[CommunityEventParticipant]
								([CommunityEventID]
								 ,CommunityMemberID						 
								 ,ResponseDate
								 ,ResponseText
								 ,EventStatusID
								 )
							SELECT  @CommunityEventID ,T.DATA,GETDATE(),'',1 
							FROM SPLIT(@InvitedCommunityMemberID,',') T
							WHERE T.Data NOT IN (SELECT CommunityMemberID FROM CommunityEventParticipant WHERE CommunityEventID = @CommunityEventID);
					COMMIT TRANSACTION;
				END
			select @CommunityEventID

			END TRY
		BEGIN CATCH
			IF @@TRANCOUNT > 0
				BEGIN				
				ROLLBACK TRANSACTION
				 select 0
			END
			EXEC uspErrorHandling;
		END CATCH;
END

GO

