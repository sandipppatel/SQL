CREATE FUNCTION [dbo].[UDF_GetStatusOfActiveInStageRequirements](
-- =============================================
-- Author:		Vaibhavi Raval
-- Create date:	21 July 2020
-- Description:	to get all requirements active in passed stage
-- =============================================
-- Add the parameters for the function here
@Stage INT = 0)
RETURNS @ResultTable TABLE(RequirementID INT)
AS
     BEGIN
         -- Fill the table variable with the rows for your result set
         IF @Stage = 3
             BEGIN
                 INSERT INTO @ResultTable
                        SELECT DISTINCT
                               S.RequirementID
                        FROM Selection S WITH (NOLOCK)
                             JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
                             JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = SS.SelectionID                             
                             LEFT JOIN SubmissionTxn ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID
                             LEFT JOIN SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID
                        WHERE SS.ActionID = 3
                              AND SM.SubmissionStatus = 2;
             END;
         ELSE
         IF @Stage = 5
             BEGIN
                 INSERT INTO @ResultTable
                        SELECT DISTINCT
                               S.RequirementID
                        FROM Selection S WITH (NOLOCK)
                             JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
                             JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = SS.SelectionID                             
                             LEFT JOIN InterviewTXN IT WITH (NOLOCK) ON IT.MultipleSelectionID = MS.MultipleSelectionID
                             LEFT JOIN InterviewMaster IM WITH (NOLOCK) ON IM.InterviewID = IT.InterviewID
                        WHERE SS.ActionID = 5;
             END;
         ELSE
         IF @Stage = 7
             BEGIN
                 INSERT INTO @ResultTable
                        SELECT DISTINCT
                               S.RequirementID
                        FROM Selection S WITH (NOLOCK)
                             JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
                             JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = SS.SelectionID                             
                             LEFT JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
                             LEFT JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
					    INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
					    LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
                        WHERE SS.ActionID = 7
                              AND OAM.HiringStatusID = 2
						AND EPSD.EmploymentProjectStatusMasterID = 1;    
             END;;
         RETURN;
     END;

GO

