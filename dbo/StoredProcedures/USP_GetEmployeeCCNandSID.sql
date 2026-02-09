CREATE PROCEDURE [USP_GetEmployeeCCNandSID] 
-- --=============================================
--	--Author		: Shailesh Desai 
--	--Create date	: 12-FEB-2021
--	--Description	: GetEmployee Cost Center Number AND EmployeeSID
--	--Parameters	: Exec USP_GetEmployeeCCNandSID 702
-- --=============================================
--DECLARE
@EmploymentMasterID INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;             
             
                 SELECT '' AS CostCenterNumber
						,'' AS EmployeeSID
       --          FROM Selection S WITH (NOLOCK)
       --               INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
       --               INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
       --               INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
       --               INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
       --               INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
       --               LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOTxn WITH (NOLOCK) ON EOTxn.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
       --               LEFT JOIN EmploymentMaster EM WITH (NOLOCK) ON EOTxn.EmploymentMasterID = EM.EmploymentMasterID
					  --INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = EM.CandidateID
       --          WHERE EM.EmploymentMasterID = @EmploymentMasterID
             
             
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

