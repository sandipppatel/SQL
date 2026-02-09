
CREATE PROCEDURE[Usp_SC_GetAll_Unread_Notification]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 17 JAN 2023
-- Desc			: Get the list of notification for notification bar
-- EXEC Usp_SC_GetAll_Unread_Notification 13193,4923,0,1,5

-- Revised History:
--  Name : Sunil Patel
--	Date : 10th March 2023
--	DESC : Add notification for chat report 

-- =============================================
--DECLARE 
@CommunityMemberID INT = 0,
@CommunityClientID INT = 0,
@IsRead	INT = 0,
@PageNo INT=1,
@PageSize INT=5

AS
     BEGIN
         SET NOCOUNT ON;
         BEGIN TRY
             DECLARE @FirstRec INT;
            
             DECLARE @ProfileURL VARCHAR(1000);
             SELECT @ProfileURL = URLName
             FROM WebsiteURL WITH (NOLOCK)
             WHERE URLID = 1;

			 IF @PageSize IS NULL 
                 BEGIN
                     SET @PageSize = 10;
                 END;
             DECLARE @firstRecord INT;
             SET @firstRecord = (@pageNo - 1) * @pageSize;

			 SELECT RTNCloudNotificationID
			 INTO #Tmp
			 FROM  RTNCloudNotification RCN WITH(NOLOCK)
			 WHERE 
				RCN.CommunityMemberID = @CommunityMemberID AND 
				RCN.CommunityClientID = @CommunityClientID	--AND 
				--RCN.IsRead = @IsRead                        
             ORDER BY RCN.IsRead ASC, RCN.RTNCloudNotificationID DESC
			 OFFSET @FIRSTRECORD ROWS
             FETCH NEXT @PAGESIZE ROWS ONLY
			 
             SELECT 
				NotificationRequestDateTime
				,CommunityMemberID = CASE
                                     WHEN RCN.ParticipantID <> @CommunityMemberID
                                     THEN RCN.ParticipantID
                                     ELSE RCN.CommunityMemberID
                                 END,
				 RCN.CommunityClientID,
				 RCN.ParticipantID,
				 RCN.CommunityEventID,
				 NNM.NotificationID,
				 NNM.NotificationName,
				 NS.MessageTitle,
				 CONVERT(VARCHAR(19), CEM.EventStartTime, 126) AS EventStartTime,
				 CONVERT(VARCHAR(19), CEM.EventEndTime, 126) AS EventEndTime,				 
				 ISNULL(CMP.FirstName, '')+' '+ISNULL(CMP.LastName, '') AS Name,
				 CEM.Location,
				 CFOM.ObjectFileName AS FileName
			    ,CFOM.ObjectFileType AS FileType
			    ,CFOM.ObjectFileExtension AS FileExtension
			    ,CFOM.ObjectFileContent AS FileContent,
                 CRPM.ReportPostName,
                 RMT.ReasonText,
				
				 --ProfilePic = CASE WHEN CMPP.CommunityMemberProfileID IS NOT NULL
     --                         THEN CASE
     --                                  WHEN CMPP.ModifiedDate IS NULL
     --                                  THEN REPLACE(REPLACE(@ProfileURL, '#typeid#', 2), '#reqid#', CMP.CommunityMemberProfileID)
     --                                  ELSE REPLACE(REPLACE(@ProfileURL, '#typeid#', 2), '#reqid#', CMP.CommunityMemberProfileID)+'&mid='+CAST(DATEDIFF(SECOND, {d '1970-01-01'}, CMPP.ModifiedDate) AS VARCHAR)
     --                              END
     --                         ELSE NULL
     --                     END,
				NotificationMessage = (CASE
                            WHEN RCN.NotificationID = 1
                            THEN REPLACE(REPLACE(REPLACE(NS.MessageBody, '#Event Owner#', ISNULL(CMP.FirstName, '')+' '+ISNULL(CMP.LastName, '')),'#event name#', ISNULL(CEM.EventTitle, '')),'#GroupName#', ISNULL(CMG.GroupName, ''))
                            WHEN RCN.NotificationID = 2
                            THEN CASE
                                WHEN CES.EventStatusID = 2 THEN
                                    REPLACE(REPLACE(REPLACE(NS.MessageBody, '#Invitee#', ISNULL(CMP.FirstName, '')+' '+ISNULL(CMP.LastName, '')),'#status#', 'accepted'), '#event name#', ISNULL(CEM.EventTitle, '')) 
                                WHEN CES.EventStatusID = 4 THEN
                                    REPLACE(REPLACE(REPLACE(NS.MessageBody, '#Invitee#', ISNULL(CMP.FirstName, '')+' '+ISNULL(CMP.LastName, '')), '#status#', 'is still deciding to accept'), '#event name#', ISNULL(CEM.EventTitle, ''))
                                ELSE
                                    REPLACE(REPLACE(REPLACE(NS.MessageBody, '#Invitee#', ISNULL(CMP.FirstName, '')+' '+ISNULL(CMP.LastName, '')), '#status#', LOWER(CES.EventStatusText)), '#event name#', ISNULL(CEM.EventTitle, ''))
                                END    
                            WHEN RCN.NotificationID = 3
                            THEN REPLACE(REPLACE(NS.MessageBody, '#event name#', ISNULL(CEM.EventTitle, '')),'#GroupName#', ISNULL(CMG.GroupName, ''))
                            WHEN (RCN.NotificationID = 4) --Event Request Approved or Declined
                            THEN REPLACE(REPLACE(REPLACE(NS.MessageBody, '#event name#', ISNULL(CEM.EventTitle, '')),
							 '#RoleName#', ISNULL(CMP.FirstName, '')+' '+ISNULL(CMP.LastName, '')), '#GroupName#', ISNULL(CMG.GroupName, ''))
							 WHEN (RCN.NotificationID = 12) --Event Request Approved or Declined
                            THEN REPLACE(REPLACE(REPLACE(NS.MessageBody, '#event name#', ISNULL(CEM.EventTitle, '')), '#admin#', ISNULL(CMP.FirstName, '')+' '+ISNULL(CMP.LastName, '')), '#GroupName#', ISNULL(CMG.GroupName, ''))
                            WHEN RCN.NotificationID = 5
                            THEN REPLACE(REPLACE(NS.MessageBody, '#new Member name#', ISNULL(CMP.FirstName, '')+' '+ISNULL(CMP.LastName, '')), '#community name#', ISNULL(CC.CommunityClientName, ''))
                            WHEN RCN.NotificationID = 6
                            THEN REPLACE(NS.MessageBody, '#event name#', ISNULL(CEM.EventTitle, ''))
                            WHEN RCN.NotificationID = 7
                            THEN REPLACE(REPLACE(REPLACE(NS.MessageBody, '#Member name#', ISNULL(CMP.FirstName, '')+' '+ISNULL(CMP.LastName, '')), '#new member role#', ISNULL(CRM.CommunityRoleText, '')), '#community name#', ISNULL(CC.CommunityClientName,'




'))
                            WHEN RCN.NotificationID = 8
                            THEN REPLACE(REPLACE(REPLACE(NS.MessageBody, '#Member name#', ISNULL(CMP.FirstName, '')+' '+ISNULL(CMP.LastName, '')), '#community member role#', ISNULL(CRM.CommunityRoleText, '')), '#GroupName#', ISNULL(CMG.GroupName, ''))
                            WHEN RCN.NotificationID = 9
                            THEN REPLACE(REPLACE(NS.MessageBody, '#Hiring manager name#', ISNULL(CMP.FirstName, '')+' '+ISNULL(CMP.LastName, '')), '#job position#', ISNULL(CRD.CommunityJobTitleName, ''))
                            WHEN RCN.NotificationID = 10
                            THEN REPLACE(REPLACE(REPLACE(NS.MessageBody, '#Event owner#', ISNULL(CMP.FirstName, '')+' '+ISNULL(CMP.LastName, '')), '#event name#', ISNULL(CEM.EventTitle, '')), '#GroupName#', ISNULL(CMG.GroupName, ''))
                            WHEN RCN.NotificationID = 11
                            THEN REPLACE(REPLACE(NS.MessageBody, '#Trainer#', ISNULL(CMP.FirstName, '')+' '+ISNULL(CMP.LastName, '')), '#event name#', ISNULL(CEM.EventTitle, ''))
                            --WHEN RCN.NotificationID = 12
                            --THEN REPLACE(REPLACE(NS.MessageBody, '#Co. admin#', ISNULL(CMP.FirstName, '')+' '+ISNULL(CMP.LastName, '')), '#event name#', ISNULL(CEM.EventTitle, ''))
                            WHEN RCN.NotificationID = 13
                            THEN REPLACE(REPLACE(NS.MessageBody, '#Community member#', ISNULL(CMP.FirstName, '')+' '+ISNULL(CMP.LastName, '')), '#community name#', ISNULL(CC.CommunityClientName, ''))
                            WHEN RCN.NotificationID = 14
                            THEN REPLACE(REPLACE(NS.MessageBody, '#RoleName#', ISNULL(CRM.CommunityRoleText, '')), '#GroupName#', ISNULL(CMG.GroupName, ''))
                            WHEN RCN.NotificationID = 15
                            THEN REPLACE(REPLACE(NS.MessageBody, '#job position#', ISNULL(CRD.CommunityJobTitleName, '')), '#co. admin#', ISNULL(CMP.FirstName, '')+' '+ISNULL(CMP.LastName, ''))
                            WHEN RCN.NotificationID = 19
                            THEN REPLACE(NS.MessageBody, '#co. admin#', LTRIM(RTRIM(ISNULL(CMP.FirstName, '')))+' '+LTRIM(RTRIM(ISNULL(CMP.LastName, ''))))
                            WHEN RCN.NotificationID = 20
                            THEN REPLACE(NS.MessageBody, '#co. admin#', LTRIM(RTRIM(ISNULL(CMP.FirstName, '')))+' '+LTRIM(RTRIM(ISNULL(CMP.LastName, ''))))
                            WHEN RCN.NotificationID = 22
                            THEN REPLACE(REPLACE(NS.MessageBody, '#Hiring manager name#', ISNULL(CMP.FirstName, '')+' '+ISNULL(CMP.LastName, '')), '#job position#', ISNULL(CRD.CommunityJobTitleName, ''))
                            WHEN RCN.NotificationID = 23
                            THEN REPLACE(REPLACE(NS.MessageBody, '#Hiring manager name#', LTRIM(RTRIM(ISNULL(CMP.FirstName+' '+ISNULL(CMP.LastName, ''), '')))), '#job position#', ISNULL(CRD.CommunityJobTitleName, ''))
                            WHEN RCN.NotificationID = 24
                            THEN REPLACE(REPLACE(NS.MessageBody, '#Hiring manager name#', LTRIM(RTRIM(ISNULL(CMP.FirstName+' '+ISNULL(CMP.LastName, ''), '')))), '#job position#', ISNULL(CRD.CommunityJobTitleName, ''))
                            WHEN RCN.NotificationID = 26
                            THEN REPLACE(REPLACE(NS.MessageBody, '#Member name#', ISNULL(CMP.FirstName, '') +' ' + ISNULL(CMP.LastName, '')), '#community name#', ISNULL(CC.CommunityClientName, ''))                            
							WHEN RCN.NotificationID = 37
								THEN REPLACE(REPLACE(NS.MessageBody, '#MemberName#', ISNULL(CMP.FirstName, '') +' ' + ISNULL(CMP.LastName, '')), '#GroupName#', ISNULL(CGM.GroupName, ''))                            
							WHEN RCN.NotificationID = 39
								THEN REPLACE(REPLACE(NS.MessageBody, '#MemberName#', ISNULL(CMP.FirstName, '') +' ' + ISNULL(CMP.LastName, '')), '#GroupName#', ISNULL(CGM.GroupName, ''))                            
							WHEN RCN.NotificationID = 38
								THEN REPLACE(REPLACE(NS.MessageBody, '#MemberName#', ISNULL(CMP.FirstName, '') +' ' + ISNULL(CMP.LastName, '')), '#GroupName#', ISNULL(CGM.GroupName, '')) 
							WHEN (RCN.NotificationID = 45 OR RCN.NotificationID = 41) --ROleDeclined
								THEN REPLACE(NS.MessageBody, '#GroupName#', ISNULL(CMG.GroupName, ''))                            
							WHEN RCN.NotificationID = 35 OR RCN.NotificationID = 36 
								THEN 
									Replace(
										Replace(REPLACE(REPLACE(NS.MessageBody, '#MemberName#', ISNULL(CMP.FirstName, '') +' ' + ISNULL(CMP.LastName, '')), '#GroupName#', ISNULL(CMG.GroupName, ''))
											,'#Reason#',ISNULL((CASE
                                     WHEN CRPM.CommunityReportPostID <> 4
                                     THEN CRPM.ReportPostName
                                     ELSE RMT.ReasonText
                                 END),''))
										,'#Date#',ISNULL(convert(varchar(12), DATEADD(Day,RMT.NumberOfDay,RMT.ActionTakenDate),101),''))    
							
							WHEN RCN.NotificationID = 40
								THEN REPLACE(
										REPLACE(REPLACE(NS.MessageBody, '#MemberName#', ISNULL(CMP.FirstName, '') +' ' + ISNULL(CMP.LastName, '')), '#GroupName#', ISNULL(CMG.GroupName, ''))                            
										,'#RoleName#',CRM.CommunityRoleText)
							WHEN RCN.NotificationID = 43 --RoleAssignment
								THEN REPLACE(REPLACE(
										REPLACE(REPLACE(NS.MessageBody, '#MemberName#', ISNULL(CMP.FirstName, '') +' ' + ISNULL(CMP.LastName, '')), '#GroupName#', ISNULL(CMG.GroupName, ''))                            
										,'#RoleName#',CRM.CommunityRoleText),'#ActionStatus#',(CASE WHEN RCN.EventStatusID= 2 THEN 'accepted' ELSE 'declined' END))
							WHEN RCN.NotificationID = 48 
								THEN REPLACE(NS.MessageBody,'#GroupName#', ISNULL(CMG.GroupName, ''))              
						    WHEN ( RCN.NotificationID = 46 OR RCN.NotificationID = 47) --Mentorship Accepted/Declined
								THEN REPLACE(
										REPLACE(REPLACE(NS.MessageBody, '#MemberName#', ISNULL(CMP.FirstName, '') +' ' + ISNULL(CMP.LastName, '')), '#GroupName#', ISNULL(CMG.GroupName, ''))                            
										,'#RoleName#',CRM.CommunityRoleText)	
							--WHEN NNM.NotificationID = 48
							--	THEN REPLACE(
							--			REPLACE(REPLACE(NS.MessageBody, '#MemberName#', ISNULL(CMP.FirstName, '') +' ' + ISNULL(CMP.LastName, '')), '#ReportedMemberName#', ISNULL(Sender.FirstName, '') +' ' + ISNULL(Sender.LastName, ''))                            
							--			,'#Reason#',ISNULL(CRPM.ReportPostName,''))	 
							WHEN NNM.NotificationID = 49
								THEN REPLACE(NS.MessageBody, '#MemberName#', ISNULL(CMP.FirstName, '') +' ' + ISNULL(CMP.LastName, ''))		
							WHEN NNM.NotificationID = 50
								THEN REPLACE(
										REPLACE(REPLACE(NS.MessageBody, '#MemberName#', ISNULL(CMP.FirstName, '') +' ' + ISNULL(CMP.LastName, '')), '#ReportedMemberName#', ISNULL(Sender.FirstName, '') +' ' + ISNULL(Sender.LastName, ''))                            
										,'#Reason#',ISNULL(CRPM.ReportPostName,''))
							WHEN NNM.NotificationID = 51
								THEN REPLACE(NS.MessageBody, '#MemberName#', ISNULL(CMP.FirstName, '') +' ' + ISNULL(CMP.LastName, ''))
							WHEN NNM.NotificationID IN (52,53,54,55,56,57)
								THEN NS.MessageBody  
							WHEN NNM.NotificationID = 59
								THEN REPLACE(
										REPLACE(NS.MessageBody, '#GroupName#', ISNULL(CMG.GroupName, ''))                            
										,'#Reason#',ISNULL(CRAM.ReportText,''))	
							WHEN RCN.NotificationID = 60
								THEN REPLACE(REPLACE(REPLACE(NS.MessageBody, '#MemberName#', ISNULL(CMP.FirstName, '') +' ' + ISNULL(CMP.LastName, '')),
									 '#GroupName#', ISNULL(CMG.GroupName, '')),
									 '#RoleName#',CRM.CommunityRoleText)                            
							WHEN RCN.NotificationID in(61,62,63,64,65,66)
								THEN REPLACE(NS.MessageBody,'#GroupName#', ISNULL(CMG.GroupName, ''))	
						    WHEN NNM.NotificationID = 71
								THEN REPLACE(
										REPLACE(REPLACE(NS.MessageBody, '#MemberName#', ISNULL(CMP.FirstName, '') +' ' + ISNULL(CMP.LastName, '')), '#ReportedMemberName#', ISNULL(Sender.FirstName, '') +' ' + ISNULL(Sender.LastName, ''))                            
										,'#Reason#',ISNULL((CASE
                                     WHEN CRPM.CommunityReportPostID <> 4
                                     THEN CRPM.ReportPostName
                                     ELSE RMT.ReasonText
                                 END),''))
							WHEN NNM.NotificationID = 72
								THEN REPLACE
										(REPLACE(NS.MessageBody, '#MemberName#',
										 ISNULL(CMP.FirstName, '') +' ' + ISNULL(CMP.LastName, '')),
										  '#GroupName#', ISNULL(CMG.GroupName, ''))																                
                            
							WHEN NNM.NotificationID = 73
								THEN REPLACE
										(REPLACE(Replace(NS.MessageBody, '#MemberName#',
										 ISNULL(CMP.FirstName, '') +' ' + ISNULL(CMP.LastName, '')),
										  '#GroupName#', ISNULL(CMG.GroupName, '')),'#Role#',ISNULL(CRM.CommunityRoleText, ''))																                                          
							WHEN NNM.NotificationID = 74
								THEN REPLACE
										(REPLACE(NS.MessageBody, '#MemberName#',
										 ISNULL(CMP.FirstName, '') +' ' + ISNULL(CMP.LastName, '')),
										  '#GroupName#', ISNULL(CMG.GroupName, ''))																									                																												                
                            END),
				 RCN.IsRead,
				 RCN.RTNCloudNotificationID
				 ,COUNT(1) OVER() AS TotalCount
             FROM #Tmp T
				INNER JOIN RTNCloudNotification RCN WITH(NOLOCK) 
					ON RCN.RTNCloudNotificationID=t.RTNCloudNotificationID
				INNER JOIN NotificationNameMaster NNM WITH (NOLOCK) 
					ON NNM.NotificationID = RCN.NotificationID
                INNER JOIN NotificationSetting NS WITH (NOLOCK) 
					ON NS.NotificationSettingID = NNM.NotificationSettingID
                LEFT JOIN CommunityMemberProfile CMP WITH (NOLOCK) 
					ON CMP.CommunityMemberID = RCN.ParticipantID
				LEFT JOIN CommunityMemberProfile Sender WITH (NOLOCK) 
					ON Sender.CommunityMemberID = RCN.ReportMemberId
                LEFT JOIN CommunityEventMaster CEM WITH (NOLOCK) 
					ON CEM.CommunityEventID = RCN.CommunityEventID
                LEFT JOIN CommunityEventStatusMaster CES WITH (NOLOCK) 
					ON CES.EventStatusID = RCN.EventParticipantStatus
                LEFT JOIN CommunityRoleMaster CRM WITH (NOLOCK) 
					ON CRM.CommunityRoleID = RCN.CommunityRoleID
                LEFT JOIN CommunityClient CC WITH (NOLOCK) 
					ON CC.CommunityClientID = RCN.CommunityClientID
                LEFT JOIN CommunityJobTitleMaster CJM WITH (NOLOCK) 
					ON CJM.CommunityJobTitleID = RCN.CommunityMemberJobTitleID
				 LEFT JOIN CommunityMemberRoleTxn CMR WITH (NOLOCK) 
					ON CMR.CommunityRoleID = RCN.CommunityRoleID
					AND CMR.CommunityMemberID = @CommunityMemberID
            --   LEFT JOIN CommunityMemberRoleTxn R WITH (NOLOCK) 
			      --ON R.CommunityMemberID = RCN.ParticipantID
                LEFT JOIN CommunityMemberProfilePic CMPP WITH (NOLOCK) 
					ON CMPP.CommunityMemberProfileID = CMP.CommunityMemberProfileID AND ISNULL(PictureType,1)=1
				LEFT JOIN CommunityFileObjectMaster CFOM WITH (NOLOCK)
					ON  CFOM.CommunityFileObjectID=CMPP.CommunityFileObjectID 
                LEFT JOIN CommunityRequest CR WITH (NOLOCK) 
					ON CR.CommunityRequestID = RCN.CommunityRequestID
                LEFT JOIN CommunityRequestDetail CRD WITH (NOLOCK) 
					ON CRD.CommunityRequestID = RCN.CommunityRequestID
				LEFT JOIN Post P WITH(NOLOCK)
					ON P.PostID=RCN.PostID
				LEFT JOIN CommunityGroupMaster CGM WITH(NOLOCK)
					ON CGM.CommunityGroupID=P.CommunityGroupID
				LEFT JOIN CommunityGroupMaster CMG WITH(NOLOCK)
					ON CMG.CommunityGroupID=RCN.CommunityGroupID
				LEFT JOIN ReportMemberTxn RMT WITH(NOLOCK)
					ON RMT.ReportMemberTxnID=RCN.ReportMemberTxnID
				LEFT JOIN CommunityReportPostMaster CRPM WITH(NOLOCK)
					ON CRPM.CommunityReportPostID=RMT.CommunityReportPostID
				LEFT JOIN ReportActionsMaster CRAM WITH(NOLOCK)
					ON CRAM.ReportActionsID=RMT.ReportActionsID
             WHERE 
				RCN.CommunityMemberID = @CommunityMemberID AND 
				RCN.CommunityClientID = @CommunityClientID	--AND 
				--RCN.IsRead = @IsRead                        
             ORDER BY RCN.NotificationRequestDateTime DESC
			
			UPDATE RTNCloudNotification SET IsRead=1 WHERE RTNCloudNotificationID IN(SELECT RTNCloudNotificationID FROM #tmp)
			DROP Table #tmp
             
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;             
         END CATCH;
     END;

GO

