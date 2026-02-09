
CREATE PROCEDURE [Usp_SC_GetAll_Interview_Schedules]
-- =============================================
-- Author:		Haresh Kyada
-- Create date:	09 AUG 2022
-- Description:	Get the list of interview round schedule with candidate 
-- EXEC Usp_SC_GetAll_Interview_Schedules 2202
-- =============================================
@InterviewID INT = 0
AS
     BEGIN
         SET NOCOUNT ON;
		    BEGIN TRY			            
				SELECT  MeetingName=CASE WHEN IM.MeetingName IS NULL THEN concat(JM.JobTitleText ,':', isnull(Cm.FirstName, '') + ' ' + ISNULL(cm.LastName, '') )
						ELSE
							IM.MeetingName
						END
						,IM.InterviewMeetingPurposeID	
						,IMP.MeetingPurpose	
						,IM.InterviewID
						,ID.InterviewDetailID				
			    FROM  InterviewMaster IM with (NoLock) 					  
				LEFT join  InterviewMeetingPurposeMaster IMP with (NoLock) 
					ON IMP.InterviewMeetingPurposeID =IM.InterviewMeetingPurposeID
				INNER JOIN InterviewDetail ID WITH (NOLOCK) 
					ON ID.InterviewID = IM.InterviewID							  
				INNER JOIN InterviewTXN IT WITH (NOLOCK)
				    ON IT.InterviewID=IM.InterviewID
				INNER JOIN MultipleSelection MS WITH (NOLOCK) 
			        ON MS.MultipleSelectionID = IT.MultipleSelectionID 
				INNER JOIN Selection S  WITH (NOLOCK) 
			        ON S.SelectionID= MS.SelectionID			    
				INNER JOIN RequirementMaster RM with (NoLock) 
				    ON RM.RequirementID = S.RequirementID
			    INNER JOIN JobTitleMaster JM with (NoLock) 
				    ON JM.JobTitleID = RM.JobTitleID 
				INNER JOIN CandidateMaster CM with (NoLock) 
					ON CM.CandidateID=S.CandidateID						  
				WHERE IT.InterviewID = @InterviewID									 							 			             
            END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
         SET NOCOUNT OFF;
     END

GO

