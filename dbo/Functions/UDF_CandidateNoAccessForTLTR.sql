CREATE FUNCTION [dbo].[UDF_CandidateNoAccessForTLTR]

/*
--==============================================================
--Author		: Vaibhavi Raval
--Updated On	: 05/May/2020
--Description	: Search for Candidate no Access based on Uses Role and it's Company...............
SELECT dbo.[UDF_CandidateNoAccessForTLTR](3,5079)
*/

(@UserID      INT,
 @CandidateID INT)
RETURNS INT
AS
     BEGIN
         DECLARE @RoleID INT= 0, @CIDs VARCHAR(100)= COALESCE(
                                                             (
                                                                 SELECT [dbo].[UDF_GetCompanyIDs]()
                                                             )+',', ''), @CompID BIT= 0, @RES BIT= 0;
         IF @UserID > 0
             BEGIN
                 SELECT @RoleID = RoleID,
                        @CompID = CompanyID
                 FROM UserMaster WITH (NOLOCK)
                 WHERE UserID = @UserID;
             END;
         SELECT @RES = CASE
                           WHEN(@RoleID IN(4, 5)
                AND @CompID = 1
                AND CF.FlagID IN(8, 9))
                           THEN 1
                           WHEN(@RoleID IN(4, 5)
         AND @CompID = 1
         AND CM.CompanyID IN
                               (
                                   SELECT ISNULL(CAST(Data AS INT), 0)
                                   FROM dbo.Split(@CIDs, ',')
                               )
         AND NOT EXISTS
                               (
                                   SELECT 1
                                   FROM vw_CandidateOfOtherSupplierForTLTR T WITH (NOLOCK)
                                   WHERE T.CandidateID = CM.CandidateID
                                         AND T.UserID = @UserID
                               ))
                 AND ((CF.FlagID IS NULL
                       AND 1 = 1)
                      OR CF.FlagID NOT IN(8, 9))
                           THEN 0
                           WHEN(@RoleID IN(4, 5)
         AND @CompID = 1
         AND NOT EXISTS
                               (
                                   SELECT 1
                                   FROM vw_CandidateOfOtherSupplierForTLTR T WITH (NOLOCK)
                                   WHERE T.CandidateID = CM.CandidateID
                                         AND T.UserID = @UserID
                               ))
                           THEN 1
                           ELSE 0
                       END
         FROM CandidateMaster CM WITH (NOLOCK)
              LEFT JOIN CandidateFlag CF WITH (NOLOCK) ON CM.CandidateID = CF.CandidateID
         WHERE CM.CandidateID = @CandidateID;
         RETURN @RES;
     END;

GO

