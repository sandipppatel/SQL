
CREATE PROCEDURE [usp_Report_CandidateReferral]
-- =============================================
-- Author		: SANDIP PATEL
-- Create date	: 21-03-2017
-- Description	: Get All Record of dbo.CandidateReferral
-- Parameters	: Exec [Usp_Report_CandidateReferral] 1,0
-- =============================================
@PageNo   INT = 1,
@PageSize INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             IF(@PageSize = 0)
                 BEGIN
                     SELECT @PageSize = COUNT(0)
                     FROM CandidateReferral WITH (NOLOCK);
                 END;

             DECLARE @firstRecord INT;
             SET @firstRecord = (@pageNo - 1) * @pageSize;

             SELECT CR.CandidateReferredByID,
                    CR.CandidateID,
                    REPLACE(IsNULL(CM.FirstName,''),' ','') +' '+ rtrim(isnull(CM.LastName,'')) as CandidateName,
                    CM.Email,
                    CM.Mobile,
                    CM.Home,
                    CM.[Work],
                    ISNULL(cmr.CandidateID,0) AS RefferedCandidateID,
                    CMTR.ClientName AS ReferredClient,
                    cr.ReferredEmail,
				--	REPLACE(IsNULL(CMR.FirstName,'--'),' ','') +' '+ rtrim(isnull(CMR.LastName,'--')) as ReferredName,
                    cr.ReferredName,
                    cr.ReferredPhone,
                    --cmr.FirstName,
                    --cmr.LastName,
                    Submission =
             (
                 SELECT COUNT(1)
                 FROM Selection S WITH (NOLOCK)
                      INNER JOIN MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
                      INNER JOIN SubmissionTXN STxn WITH (NOLOCK) ON STxn.MultipleSelectionID = MS.MultipleSelectionID
                      INNER JOIN SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID = stxn.SubmissionID
			 WHERE S.CandidateID = CM.CandidateID
                       AND MS.ActionTaken = 3
                       AND SM.SubmissionStatus = 2
             ),
                    Shortlist =
             (
                 SELECT COUNT(1)
                 FROM Selection S WITH (NOLOCK)
                      INNER JOIN MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
                 WHERE S.CandidateID = CM.CandidateID
                       AND MS.ActionTaken = 4
             ),
                    Interview =
             (
                 SELECT COUNT(1)
                 FROM Selection S WITH (NOLOCK)
                      INNER JOIN MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
                 WHERE S.CandidateID = CM.CandidateID
                       AND MS.ActionTaken = 5
             ),
                    [OfferReceived] =
             (
                 SELECT COUNT(1)
                 FROM Selection S WITH (NOLOCK)
                      INNER JOIN MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
                 WHERE S.CandidateID = CM.CandidateID
                       AND MS.ActionTaken = 6
             ),
                    [Hired] =
             (
                 SELECT COUNT(1)
                 FROM Selection S WITH (NOLOCK)
                      INNER JOIN MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
                      INNER JOIN OfferAcceptedTXN OATxn WITH (NOLOCK) ON OATxn.MultipleSelectionID = MS.MultipleSelectionID
                      INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OATxn.OfferAcceptedID
                 WHERE S.CandidateID = CM.CandidateID
                       AND MS.ActionTaken = 7
                       AND OAM.HiringStatusID IN(1, 2)
             ),
                    [NotHired] =
             (
                 SELECT COUNT(1)
                 FROM Selection S WITH (NOLOCK)
                      INNER JOIN MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
                      INNER JOIN OfferAcceptedTXN OATxn WITH (NOLOCK) ON OATxn.MultipleSelectionID = MS.MultipleSelectionID
                      INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OATxn.OfferAcceptedID
                 WHERE S.CandidateID = CM.CandidateID
                       AND MS.ActionTaken = 7
                       AND OAM.HiringStatusID IN(3)
             ),
                    [Rejected] =
             (
                 SELECT COUNT(1)
                 FROM Selection S WITH (NOLOCK)
                      INNER JOIN MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
                 WHERE S.CandidateID = CM.CandidateID
                       AND MS.ActionTaken = 9
             ),
                    [Withdraw] =
             (
                 SELECT COUNT(1)
                 FROM Selection S WITH (NOLOCK)
                      INNER JOIN MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
                 WHERE S.CandidateID = CM.CandidateID
                       AND MS.ActionTaken = 10
             )
			 ,Count(0) Over() as TotalCount
             FROM CandidateReferral CR WITH (NOLOCK)
                  INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CR.CandidateID = CM.CandidateID
                  LEFT JOIN CandidateMaster CMR WITH (NOLOCK) ON(CMR.Email = CR.ReferredEmail
                                                                 OR CMR.Mobile = CR.ReferredPhone)
			   LEFT JOIN ClientMaster CMTR WITH(NOLOCK) ON CMTR.ClientID = CR.ClientID 
             WHERE(CR.ReferredName IS NOT NULL
                   OR CR.ReferredEmail IS NOT NULL
                   OR CR.ReferredPhone IS NOT NULL)
             ORDER BY CR.CandidateID

             OFFSET @firstRecord ROWS FETCH NEXT @pageSize ROWS ONLY
             OPTION(RECOMPILE);

         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

