CREATE PROCEDURE [dbo].[Usp_SC_HotJobs_HighPriorityOnly_Paged]
--declare
@PageNo INT = 1,
    @PageSize INT = 20,
    @Keywords NVARCHAR(500) = '',
    @CompanyID INT =0,
    @ClientID INT = 0,
    @CountryID INT = 0
AS
BEGIN
    BEGIN TRY
        SET NOCOUNT ON;

        IF @PageNo <= 0 SET @PageNo = 1;
        DECLARE @FirstRec INT = (@PageNo - 1) * @PageSize;

        DECLARE @param INT = 5;
        DECLARE @cat_point INT = 6;
        DECLARE @bill_point INT = 3;

        ;WITH HotJobs AS (
            SELECT 
                RM.RequirementID,
                RM.RequirementCode,
                JTM.JobTitleText AS JobTitle,
                CLM.ClientName,
                RL.City,
                RL.StateShortName,
                RL.CountryID,
                SM.StatusName,
                ISNULL(STUFF((
                    SELECT ' / ' + UM.DisplayUserName
                    FROM RequirementAssignTxn RAS WITH (NOLOCK)
                    INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = RAS.UserID
                    WHERE RAS.IsRequirementAssignedActive = 1 AND RAS.RequirementID = RM.RequirementID
                    FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 3, ''), 'Not Assign') AS Owners,

                Cat_Point = CASE
                    WHEN RM.CategoryID = 1 THEN @cat_point * @param
                    WHEN RM.CategoryID IN (2, 5, 8) THEN @cat_point * (@param - 1)
                    WHEN RM.CategoryID = 4 THEN @cat_point * (@param - 2)
                    WHEN RM.CategoryID = 3 THEN @cat_point * (@param - 3)
                    WHEN RM.CategoryID IN (6, 7) THEN @cat_point * (@param - 4)
                    ELSE 0
                END,

                Bill_Point = CASE
                    WHEN RR.BillRateFromClient > 50 THEN @bill_point * @param
                    WHEN RR.BillRateFromClient BETWEEN 40 AND 50 THEN @bill_point * (@param - 1)
                    WHEN RR.BillRateFromClient BETWEEN 30 AND 40 THEN @bill_point * (@param - 2)
                    WHEN RR.BillRateFromClient BETWEEN 25 AND 30 THEN @bill_point * (@param - 3)
                    WHEN RR.BillRateFromClient BETWEEN 15 AND 25 THEN @bill_point * (@param - 4)
                    ELSE 0
                END,

                GrossMargin = CASE
                    WHEN RR.BillRateFromClient > 0 THEN
                        CASE
                            WHEN 100 - ROUND(RR.PayRateToCandidate * 100.0 / RR.BillRateFromClient, 1) > 35 THEN @bill_point * @param
                            WHEN 100 - ROUND(RR.PayRateToCandidate * 100.0 / RR.BillRateFromClient, 1) BETWEEN 30 AND 35 THEN @bill_point * (@param - 1)
                            WHEN 100 - ROUND(RR.PayRateToCandidate * 100.0 / RR.BillRateFromClient, 1) BETWEEN 25 AND 30 THEN @bill_point * (@param - 2)
                            WHEN 100 - ROUND(RR.PayRateToCandidate * 100.0 / RR.BillRateFromClient, 1) BETWEEN 20 AND 25 THEN @bill_point * (@param - 3)
                            WHEN 100 - ROUND(RR.PayRateToCandidate * 100.0 / RR.BillRateFromClient, 1) < 20 THEN @bill_point * (@param - 4)
                            ELSE 0
                        END
                    ELSE 0
                END,

                LocationPoint = (
                    SELECT TOP 1 Points
                    FROM RequirementPriorityLocationMaster WITH (NOLOCK)
                    WHERE LocationName LIKE ISNULL(RL.StateName, '') + '%'
                ),

                LengthOfProject_Duration = CASE
                    WHEN dbo.RemoveNonNumericCharacters(ISNULL(REPLACE(REPLACE(SUBSTRING(RM.RequirementDuration, PATINDEX('%[0-9]%', RM.RequirementDuration), 2), '-', ''), '+', ''), 0)) * 30 BETWEEN 1 AND 60 THEN 3
                    WHEN dbo.RemoveNonNumericCharacters(ISNULL(REPLACE(REPLACE(SUBSTRING(RM.RequirementDuration, PATINDEX('%[0-9]%', RM.RequirementDuration), 2), '-', ''), '+', ''), 0)) * 30 BETWEEN 61 AND 90 THEN 4
                    WHEN dbo.RemoveNonNumericCharacters(ISNULL(REPLACE(REPLACE(SUBSTRING(RM.RequirementDuration, PATINDEX('%[0-9]%', RM.RequirementDuration), 2), '-', ''), '+', ''), 0)) * 30 > 90 THEN 5
                    ELSE 0
                END,

                ClientStatus = CASE
                    WHEN DATEDIFF(DAY, CLM.CreatedDate, GETDATE()) <= 182 THEN @cat_point * @param
                    WHEN DATEDIFF(DAY, CLM.CreatedDate, GETDATE()) <= 365 THEN @cat_point * @param
                    WHEN DATEDIFF(DAY, CLM.CreatedDate, GETDATE()) <= 730 THEN @cat_point * (@param - 2)
                    ELSE @cat_point * (@param - 1)
                END
            FROM RequirementMaster RM WITH (NOLOCK)
            INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID
            INNER JOIN RequirementRate RR WITH (NOLOCK) ON RR.RequirementID = RM.RequirementID
            INNER JOIN ClientMaster CLM WITH (NOLOCK) ON CLM.ClientID = RM.ClientID
            INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
            INNER JOIN VW_RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = RM.RequirementID
            INNER JOIN StatusMaster SM WITH (NOLOCK) ON SM.StatusID = RST.StatusID
            LEFT JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
            WHERE 
                RM.ClientID <> 110
                AND RST.StatusID IN (1, 6)
                AND RUT.TeamLead IS NOT NULL 
                AND RUT.AccountManager IS NOT NULL
                AND NOT EXISTS (
                    SELECT 1 FROM vw_TotalSubmission V WHERE V.RequirementID = RM.RequirementID
                )
                AND (@CompanyID = 0 OR RM.CompanyID = @CompanyID)
                AND (@ClientID = 0 OR RM.ClientID = @ClientID)
                AND (@CountryID = 0 OR RL.CountryID = @CountryID)
				--AND (
				--    @Keywords IS NULL OR @Keywords = ''
				--    OR (
				--        CONTAINS(RM.RequirementCode, @Keywords)
				--        OR CONTAINS(JTM.JobTitleText, @Keywords)
				--    )
				--)
        )

        SELECT 
            RequirementID,
            RequirementCode,
            JobTitle AS [Job Title],
            ClientName AS [Client Name],
            City + ', ' + StateShortName AS [Location],
            'High' AS ReqPriority,
            Owners,
            StatusName AS [Status]
        FROM HotJobs
        WHERE 
            ISNULL(Cat_Point, 0) + ISNULL(Bill_Point, 0) + ISNULL(GrossMargin, 0) 
            + ISNULL(LocationPoint, 0) + ISNULL(ClientStatus, 0) + ISNULL(LengthOfProject_Duration, 0) BETWEEN 90 AND 100
        ORDER BY RequirementID DESC
        OFFSET @FirstRec ROWS FETCH NEXT @PageSize ROWS ONLY;

    END TRY
    BEGIN CATCH
        EXEC uspErrorHandling;
    END CATCH
END

GO

