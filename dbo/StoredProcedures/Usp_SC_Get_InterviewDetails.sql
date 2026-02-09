

CREATE PROCEDURE [Usp_SC_Get_InterviewDetails]
-- =============================================
-- Author:		Vishakha Thorave
-- Create date:	12 May 2022
-- Description:	Get Job Requirements
-- EXEC Usp_SC_Get_InterviewDetails 11053
-- =============================================
-- Author:		Aravindhan R
-- Create date:	26 May 2022
-- Description: Changes on candidate Name, included candidate ID,Requirement Code
-- EXEC Usp_SC_Get_InterviewDetails 11077
-- =============================================
-- Author:		Haresh Kyada
-- Create date:	12 JUL 2022
-- Description: included Hiring mnager address if interview location is not available
-- =============================================
@InterviewID INT = 0
,@InterviewDetailID INT=0
AS
     BEGIN
         SET NOCOUNT ON;
            BEGIN TRY			            
                select top 1
				         CM.CandidateID
					   ,RM.RequirementID
					   ,isnull(Cm.FirstName, '') + ' ' + ISNULL(cm.LastName, '') CandidateName	
					   ,RM.RequirementCode			       
					   ,IM.Duration
					   ,JM.JobTitleText 
					   ,CM.Email
					   ,CC.ClientName CompanyName
					   ,C.CityName
					   ,SM.StateName
					   ,StartTime=CASE WHEN IM.InterviewStartTime IS NOT NULL THEN
							Convert(varchar(20),FORMAT(CONVERT(DATETIME, ISNULL(IM.InterviewStartTime,SlotStartTime), 0), 'hh:mm tt'))
						ELSE
							Convert(varchar(20),FORMAT(CONVERT(DATETIME, ISNULL(ID.InterviewStartTime,SlotStartTime), 0), 'hh:mm tt') )
						END
					   ,EndTime=CASE WHEN IM.InterviewEndTime IS NOT NULL  THEN 
							Convert(varchar(20),FORMAT (CONVERT(DATETIME, ISNULL(IM.InterviewEndTime,SlotEndTime) , 0), 'hh:mm tt') )
						ELSE
							Convert(varchar(20),FORMAT (CONVERT(DATETIME, ISNULL(ID.InterviewEndTime,SlotEndTime) , 0), 'hh:mm tt') )
						END					   
					   ,FORMAT(ID.InterviewDateTime,'MM/dd/yyyy')as StartDate					   
					   ,ID.VideoUrl
					   ,UM.UserEmail AdminEmail
					   ,HM.Email HiringManagerEmail
					   ,'' UserTimezone
					   ,Im.InterviewComment
					   ,iNotes.Notes
					   ,HM.ClientHiringManagerName	
					   ,IM.InterviewID
					   ,InterviewType=CASE WHEN IM.InterviewType IN(3,4,6,7) THEN 5 ELSE IM.InterviewType END -- HireVue = 3,Skype = 4,WebEx = 5,MSTeam = 6,Zoom = 7,
					   ,InterviewTypeText=CASE WHEN IM.InterviewType IN(3,4,5,6,7) THEN 'Video Call'
						                       WHEN IM.InterviewType IN(2) THEN 'Audio Call' 
											   ELSE 'In-Person' END -- HireVue = 3,Skype = 4,WebEx = 5,MSTeam = 6,Zoom = 7,
					   ,3 AS TalentChannelID--SourcePros database 	
					   ,ISNULL(ID.TimeZoneId, 15) AS TimeZoneId
					   ,ISNULL(ID.CandidateTimeZoneID, 15) AS CandidateTimeZoneId		
					   ,ID.InterviewDetailID 
					   ,S.SelectionID  
					   ,IM.ClientHiringManagerID
					   ,ID.InterviewAppeal
					   ,ID.InterviewResultID
					   ,MeetingName=CASE WHEN IM.MeetingName IS NULL THEN concat(JM.JobTitleText ,':', isnull(Cm.FirstName, '') + ' ' + ISNULL(cm.LastName, '') )
						ELSE
							IM.MeetingName
						END
						,Attendees=HM.ClientHiringManagerName--REVERSE(STUFF(REVERSE(CONCAT(ISNULL(Cm.FirstName, '') + ' ' + ISNULL(cm.LastName, ''),',',HM.ClientHiringManagerName,',')), 1, 1, ''))
						,AdditionalAttendees=STUFF
							(
								(
									SELECT CONCAT(',', CHM.ClientHiringManagerName)
									FROM InterviewAttendeesTxn IM WITH (NOLOCK) 
									INNER JOIN ClientHiringManagerMaster CHM WITH (NOLOCK) 
										ON CHM.ClientHiringManagerID=IM.ClientHiringManagerID
									WHERE  IM.InterviewID = @InterviewID								 	
									FOR XML PATH('')
								)
								, 1, 1, ''
							)
							,AdditionalAttendeesIDs=STUFF
							(
								(
									SELECT CONCAT(',', CHM.ClientHiringManagerID)
									FROM InterviewAttendeesTxn IM WITH (NOLOCK) 
									INNER JOIN ClientHiringManagerMaster CHM WITH (NOLOCK) 
										ON CHM.ClientHiringManagerID=IM.ClientHiringManagerID
									WHERE  IM.InterviewID = @InterviewID								 	
									FOR XML PATH('')
								)
								, 1, 1, ''
							)
						,UserTypeID
						,IM.InterviewMeetingPurposeID
						,IMP.MeetingPurpose
						,AD.FullAddress
						,AD.AddressID
						,TZIn.Identifier as InterviewTimeZoneText
			    FROM CandidateMaster CM with (NoLock) 
                inner join selection s  with (NoLock) 
			            on S.CandidateID = CM.CandidateID 
			    inner join MultipleSelection MS with (NoLock) 
			            on MS.SelectionID = s.SelectionID
			 	inner join InterviewTXN IT with (NoLock)
				        on IT.MultipleSelectionID =Ms.MultipleSelectionID				
				inner join  InterviewMaster IM with (NoLock) 
					   on IT.InterviewID =IM.InterviewID
				LEFT join  InterviewMeetingPurposeMaster IMP with (NoLock) 
					   on IMP.InterviewMeetingPurposeID =IM.InterviewMeetingPurposeID
				LEFT JOIN InterviewNotes iNotes WITH(NOLOCK)
					ON iNotes.InterviewID=IM.InterviewID
				LEFT JOIN (SELECT InterviewID,UserTypeID,InterviewStartTime as SlotStartTime,InterviewEndTime as SlotEndTime,Row_Number()Over(Order by InterviewTimeSlotTxnID DESC)SeqNum
					FROM InterviewTimeSlotTxn with (noLock) 
					WHERE  InterviewID = @InterviewID AND IsActive=1
					AND InterviewDetailID=@InterviewDetailID
				)SlotBy ON SlotBy.InterviewID=IM.InterviewID AND SeqNum=1 
				INNER JOIN(SELECT ID.*,Row_Number()Over(Order by ID.InterviewDetailID DESC)RowNum
					FROM InterviewDetail ID with (NoLock) WHERE ID.InterviewID = @InterviewID
					AND ID.InterviewDetailID=@InterviewDetailID		
				)ID ON ID.InterviewID=IM.InterviewID  AND RowNum=1			  
				LEFT JOIN Timezone TZIn with (NoLock) 
				      ON TZIn.ID =Id.TimeZoneId			
				INNER JOIN RequirementMaster RM with (NoLock) 
				      ON RM.RequirementID = S.RequirementID
			    LEFT JOIN RequirementLocation RL with (NoLock) 
				      ON RM.RequirementID = RL.RequirementID
                LEFT JOIN AddressMaster am WITH (nolock)
			          ON am.AddressID = RL.AddressID
                LEFT JOIN ZIPCodeMaster zm WITH (nolock) 
				      ON zm.ZIPCodeID = am.ZIPCodeID
                LEFT JOIN CityMaster C WITH (nolock) 
				      ON C.CityID = zm.CityID
                LEFT JOIN StateMaster SM WITH (nolock) 
				      ON SM.StateID = C.StateID
                INNER JOIN ClientMaster CC with (NoLock) 
				      ON CC.ClientID = RM.ClientID
				INNER JOIN JobTitleMaster JM with (NoLock) 
				      ON JM.JobTitleID = RM.JobTitleID 
			    INNER JOIN RequirementUserTxn RU with (NoLock) 
				      ON Ru.RequirementID = RM.RequirementID 
				INNER JOIN UserMaster UM with (NoLock) 
				      ON UM.UserID= RU.AccountManager
			    LEFT JOIN ClientHiringManagerMaster HM with (NoLock) 
				      ON HM.ClientHiringManagerID= IM.ClientHiringManagerID
			    LEFT JOIN ClientUserTxn CUT  with (NoLock) 
				      ON HM.ClientHiringManagerID= CUT.ClientHiringManagerID
				LEFT JOIN UserMaster U with (NoLock) 
				      ON U.UserID= CUT.UserID
				LEFT JOIN ClientHiringManagerContactTxn CHMAD WITH(NOLOCK)
					ON CHMAD.ClientHiringManagerID=IM.ClientHiringManagerID
				LEFT JOIN InterviewLocation IL WITH(NOLOCK)
					ON IL.InterviewID=IM.InterviewID
				LEFT JOIN [dbo].[vw_SC_AddressDetail] AD WITH(NOLOCK)
					ON AD.AddressID=ISNULL(IL.AddressID,CHMAD.AddressID)
				--left join LocalSettings LS with (NoLock) 
				--        on U.UserID= LS.UserID
				--left join Timezone TZ with (NoLock) 
				--        on Ls.TimeZone =TZ.Id
		        where IT.InterviewID = @InterviewID									 							 			             
            END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
         SET NOCOUNT OFF;
     END

GO

