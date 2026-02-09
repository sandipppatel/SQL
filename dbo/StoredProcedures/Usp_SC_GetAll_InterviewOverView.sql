
CREATE PROCEDURE [Usp_SC_GetAll_InterviewOverView]
-- =============================================
-- Author:		Haresh Kyada
-- Create date:	28 JUL 2022
-- Description:	Get the list of interview display in offer stage interview overview

@InterviewID INT = 0
AS
     BEGIN
         SET NOCOUNT ON;
            BEGIN TRY			            
                select 
				       ID.Duration
					   ,ID.InterviewComment
					   ,ID.Notes
					   ,ID.InterviewID
					   ,InterviewType=CASE WHEN IM.InterviewType in(3,4) THEN 5 ELSE IM.InterviewType END -- VirtualEvent = 3,VirtualOneonOne = 4
					   ,ID.InterviewDetailID 
					   ,ID.ClientHiringManagerID
					   ,ID.InterviewAppeal
					   ,ID.InterviewResultID
					   ,MeetingName=CASE WHEN IM.MeetingName IS NULL THEN concat(JTM.JobTitleText ,':', isnull(Cm.FirstName, '') + ' ' + ISNULL(cm.LastName, '') )
						ELSE
							ID.MeetingName
						END
						,IMP.MeetingPurpose						
			    FROM InterviewMaster IM with (NoLock) 					 
				INNER JOIN InterviewDetail ID WITH (NOLOCK) 
					ON ID.InterviewID = IM.InterviewID					
				LEFT JOIN  InterviewMeetingPurposeMaster IMP with (NoLock) 
					 ON IMP.InterviewMeetingPurposeID =ID.InterviewMeetingPurposeID
				INNER JOIN InterviewTxn iTxn WITH(NOLOCK)
					ON ITxn.InterviewID=IM.InterviewID
				INNER JOIN MultipleSelection MS WITH (NOLOCK) 
					ON MS.MultipleSelectionID = iTxn.MultipleSelectionID
				INNER JOIN Selection SS WITH (NOLOCK) 
					ON SS.SelectionID = MS.SelectionID				
				INNER JOIN RequirementMaster RM WITH (NOLOCK) 
					ON RM.RequirementID = SS.RequirementID
				INNER JOIN JobTitleMaster JTM WITH(NOLOCK) 
					ON JTM.JobtitleID=RM.JobTitleID	
				INNER JOIN CandidateMaster CM  WITH (NOLOCK) 
					ON CM.CandidateID = SS.CandidateID
			    WHERE IM.InterviewID = @InterviewID									 							 			             
            END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
         SET NOCOUNT OFF;
     END

GO

