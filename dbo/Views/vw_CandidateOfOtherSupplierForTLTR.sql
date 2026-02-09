CREATE VIEW [dbo].[vw_CandidateOfOtherSupplierForTLTR]
AS
     SELECT CAT.CandidateID,
            CM.CompanyID,
            CAT.UserID
     FROM CandidateAssignTxn CAT WITH (NOLOCK)
          JOIN CandidateMaster CM WITH (NOLOCK) ON CAT.CandidateID = CM.CandidateID
     --WHERE CM.CompanyID > 1;

GO

