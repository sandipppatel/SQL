CREATE PROCEDURE SP_GetCandidateDetailsByMultipleSelectionID
    @MultipleSelectionID INT
AS
BEGIN
    SELECT
        CM.FirstName,
        CM.LastName,
        CM.Email,
        MS.ActionTakenDate,
        RM.ClientJobTitle AS JobTitle,
        ClM.ClientName AS CompanyName
    FROM
        dbo.MultipleSelection MS
    INNER JOIN
        dbo.Selection S ON MS.SelectionID = S.SelectionID
    INNER JOIN
        dbo.CandidateMaster CM ON S.CandidateID = CM.CandidateID
    INNER JOIN
        dbo.RequirementMaster RM ON S.RequirementID = RM.RequirementID
    INNER JOIN
        dbo.ClientMaster ClM ON RM.ClientID = ClM.ClientID
    WHERE
        MS.MultipleSelectionID = @MultipleSelectionID;
END;

GO

