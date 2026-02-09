
CREATE PROCEDURE [Beta_Usp_Career_RTN_CandidateStatusOnAppliedJob_NotUsed] 

/*
Author		: Drashti Patel
Updated On	: 11/12/2017
Description	: View the Candidate status on applied job to specific Requirement.
Parameters	: Exec [Beta_Usp_Career_RTN_CandidateStatusOnAppliedJob]   @RequirementID = N'47366',
		@CandidateID = N'1276084'
*/

@RequirementID INT = NULL,
@CandidateID   INT = NULL
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @WebUrl VARCHAR(250)=
             (
                 SELECT [URLName]
                 FROM [dbo].[WebsiteURL]
                 WHERE [URLID] = 4
             );
             IF EXISTS
             (
                 SELECT 1
                 FROM Selection S WITH (NOLOCK)
                 WHERE CandidateID = @CandidateID
                       AND RequirementID = @RequirementID
             )
                 BEGIN
                     SELECT ROW_NUMBER() OVER(ORDER BY am1.ActionID) StatusID,
                            CASE
                                WHEN am1.ActionID = 1
                                THEN 'Application Received'
                                WHEN am1.ActionID = 2
                                THEN 'In Review'
                                WHEN am1.ActionID = 3
                                THEN 'Submitted'
                                WHEN am1.ActionID = 4
                                THEN 'Shortlisted'
                                WHEN am1.ActionID = 5
                                THEN 'Interviewed'
                                WHEN am1.ActionID = 6
                                THEN 'Offer Received'
                                WHEN am1.ActionID = 7
                                THEN 'Hired' 
                                                                     --WHEN am1.ActionID = 7 THEN 
                                                                     -- CASE WHEN x.HiringStatusID = 1  THEN 'Onboarded'
                                                                     --  WHEN x.HiringStatusID = 2  THEN 'Hired' 
                                                                     --  WHEN x.HiringStatusID = 3  THEN 'Not Hired'
                                                                     --  ELSE 'Onboarded' 
                                                                     --  END
                                ELSE ''
                            END AS ActionName,
                            x.ActionTakenDate,
                            ActionStatus = CASE
                                               WHEN am1.ActionID < x.CurrentActionID
                                               THEN 'Completed'
                                               WHEN am1.ActionID = x.CurrentActionID
                                               THEN 'Current Active'
                                               ELSE ''
                                           END				,
                            --,CASE
                            --                        WHEN am1.ActionID = 1
                            --THEN 'You have successfully applied for '+ ISNULL(JobTitleText,'........') +'.'
                            --WHEN am1.ActionID = 3
                            --THEN 'You are currently submitted to '+ ISNULL(JobTitleText,'.......') +'.'
                            --WHEN am1.ActionID = 4
                            --THEN 'You have been shortlisted for an interview.'
                            --                        WHEN am1.ActionID = 5
                            --THEN 'Your face to face interview went well and asked to come in for a second interview.'
                            --                        WHEN am1.ActionID = 7
                            --THEN 'We are pleased to inform you that you have been selected for the position of '+ ISNULL(JobTitleText,'.......') +''
                            --                        ELSE am1.ActionName
                            --                    END ActionText
                            x.SelectionID,
                     (
                         SELECT TOP 1 ProspectiveID
                         FROM ProspectiveTXN WITH (NOLOCK)
                         WHERE MultipleSelectionID = x.MultipleSelectionID
                     ) AS ProspectiveID,
                     (
                         SELECT TOP 1 PV.VendorID
                         FROM ProspectiveMaster PM WITH (NOLOCK)
                              INNER JOIN ProspectiveTXN PT WITH (NOLOCK) ON PM.ProspectiveID = PT.ProspectiveID
                              INNER JOIN ProspectiveVendor PV WITH (NOLOCK) ON PM.ProspectiveID = PV.ProspectiveID
                         WHERE PT.MultipleSelectionID = x.MultipleSelectionID
                     ) AS VendorID,
                            CRAURL = CASE
                                         WHEN AM1.ActionID = 2
                                         THEN(CASE
                                                  WHEN X.ClientID = 15
                                                  THEN REPLACE(@WebUrl, '/cra?', '/commonwealthpa?')
                                                  WHEN X.ClientID = 29
                                                  THEN REPLACE(@WebUrl, '/cra?', '/Frontier?')
                                                  ELSE @WebUrl
                                              END)
                                         ELSE NULL
                                     END
                     FROM ActionMaster AM1 WITH (NOLOCK)
                          LEFT JOIN
                     (
                         SELECT MS.SelectionID,
                                Ms.ActionTaken,
                                Ms.ActionTakenDate,
                                SS.ActionID AS CurrentActionID,
                                JTM.JobTitleText,
                                OAM.HiringStatusID,
                                MS.MultipleSelectionID,
                                RM.ClientID
                         FROM MultipleSelection MS WITH (NOLOCK)
                              INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
                              INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
                              INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = s.RequirementID
                              INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
                              LEFT JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = Ms.MultipleSelectionID
                              LEFT JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                         WHERE CandidateID = @CandidateID
                               AND s.RequirementID = @RequirementID
                               AND ms.ActionTaken <= ss.ActionID
                     ) x ON x.ActionTaken = am1.ActionID
                     WHERE AM1.ActionID IN(1, 2, 3, 4, 5, 6, 7)
                     ORDER BY am1.DisplayOrder;
                 END;
             ELSE
                 BEGIN
                     SELECT *
                     FROM dbo.UDF_GetSPStatusAndMessage(0, 207);
                     RETURN;
                 END;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
             SELECT *
             FROM dbo.UDF_GetSPStatusAndMessage(0, 207);
         END CATCH;
     END;

GO

