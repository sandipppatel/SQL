CREATE FUNCTION [dbo].[UDF_CheckIsHired](@CandidateID INT)
/*
Author :- Brajesh Kumar
Created Date : 13 Dec 2023
*/
RETURNS BIT
AS
BEGIN
    DECLARE @IsHired BIT = 0;

    IF @CandidateID > 0
        AND EXISTS (
            SELECT 1
            FROM vw_Hired hc WITH (NOLOCK)
            WHERE hc.CandidateID = @CandidateID AND ActionTaken = 7  AND 
            ((hc.HiringStatusID = 1 AND 1 = 1) OR hc.EmploymentProjectStatusMasterID IN (1, 9, 11))
        )
    BEGIN
        SET @IsHired = 1;
    END
    RETURN @IsHired;
END;

GO

