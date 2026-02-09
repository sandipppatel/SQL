
CREATE PROCEDURE [Usp_SC_Get_CommunityEventMaster]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 04 JAN 2023
-- Description	:	Get event detail for view
-- EXEC Usp_SC_Get_CommunityEventMaster 335
-- =============================================
@CommunityEventID INT = 0
AS
     BEGIN
         SET NOCOUNT ON;
		    BEGIN TRY			            
				SELECT CEM.CommunityEventID
						,CEM.EventTitle
						,CEM.EventStartTime as StartDate
						,CEM.EventStartTime as StartTime
						,CEM.EventEndTime as EndTime
						,CEM.Location
						,CEM.Description
						,CEM.LinkUrl
						,CASE WHEN CEM.IsApproved IS NULL then 'Pending' 
							WHEN  CEM.IsApproved=0 THEN 'Declined'
							ELSE 'Accepted'
							END as EventStatusText
						,CASE WHEN CEM.IsApproved IS NULL then 0
							WHEN  CEM.IsApproved=0 THEN 1
							ELSE 2
							END as EventStatus
						,TimeZoneID=ISNULL(TimeZoneID,15) --default EST
						,Duration
						,CEM.EventTypeMasterId
						,CM.Name as EventTypeText
						,ISNULL(TZ.Identifier,'Eastern Standard Time') as TimeZoneIdentifier
						,CEM.CreatedBy
						,CreatorName=ISNULL(CMP.FirstName,'')+' '+ISNULL(CMP.LastName,'')
						,CreatorEmail=CMM.Email 
					FROM CommunityEventMaster CEM
					LEFT JOIN CommunityEventTypeMaster CM
						ON CM.id=CEM.EventTypeMasterId	
					LEFT JOIN TimeZone Tz WITH(NOLOCK)
						ON Tz.Id=CEM.TimeZoneID	
					INNER JOIN CommunityMemberMAster CMM WITH(NOLOCK)
						ON CMM.CommunityMemberID=CEM.CreatedBy	
					INNER JOIN CommunityMemberProfile CMP WITH(NOLOCK)
						ON CMM.CommunityMemberID=CMP.CommunityMemberID		
		    		WHERE CEM.CommunityEventID=@CommunityEventID

				SELECT DISTINCT CMP.FirstName,CMP.LastName,CMM.Email 
					,CEP.EventStatusID,CSM.EventStatusText
					,CMG.IsActive
					,CEP.CommunityEventParticipantID
					,CEP.CommunityMemberID
					,CEP.CommunityEventID
				FROM CommunityEventParticipant CEP WITH(NOLOCK)
				INNER JOIN CommunityMemberMAster CMM WITH(NOLOCK)
					ON CMM.CommunityMemberID=CEP.CommunityMemberID
				INNER JOIN CommunityMemberProfile CMP WITH(NOLOCK)
					ON CMM.CommunityMemberID=CMP.CommunityMemberID
				INNER JOIN Communityeventstatusmaster CSM
					ON CSM.EventStatusID=CEP.EventStatusID
				INNER JOIN CommunityEventMaster CEM WITH(NOLOCK)
					ON CEM.CommunityEventID=CEP.CommunityEventID
				INNER JOIN CommunityMemberGroup CMG WITH(NOLOCK)
					ON CMG.CommunityGroupID=CEM.CommunityGroupID
					AND CMG.CommunityMemberID=CMM.CommunityMemberID
				WHERE CEP.CommunityEventID=@CommunityEventID
					AND CMG.IsActive=1

				SELECT EventAttachmentID
					,EventID
					,CommunityMemberID
					,FileName
					,FileExtension
					,FileType
				FROM CommunityEventAttachment WITH(NOLOCK) WHERE  EventID=@CommunityEventID	
				
						 							 			             
            END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
         SET NOCOUNT OFF;
     END

GO

