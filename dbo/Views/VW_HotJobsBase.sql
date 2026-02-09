CREATE VIEW [dbo].[VW_HotJobsBase]  
AS  
SELECT   
    RM.RequirementID,  
    RM.RequirementCode,  
    JTM.JobTitleText AS JobTitle,  
    CLM.ClientName,  
    RL.City,  
    RL.StateShortName,  
    RL.CountryID,  
    SM.StatusName,  
    RM.ClientID,  
    RM.CompanyID,  
    RD.CreatedDate, 
	RequirementDuration=CASE WHEN RM.JobTypeID = 5 THEN 'Permanent' ELSE ISNULL(RM.RequirementDuration, '0') END, 
	JTTM.JobTypeText,
	RQS.Skills,   RST.StatusID  
FROM RequirementMaster RM WITH (NOLOCK)  
INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID   
INNER JOIN StatusMaster SM WITH (NOLOCK) ON SM.StatusID = RST.StatusID  
LEFT OUTER JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID
INNER JOIN RequirementRate RR WITH (NOLOCK) ON RR.RequirementID = RM.RequirementID  
INNER JOIN ClientMaster CLM WITH (NOLOCK) ON CLM.ClientID = RM.ClientID  
INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID  
INNER JOIN VW_RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = RM.RequirementID  
LEFT JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID  
LEFT JOIN JobTypeMaster JTTM WITH (NOLOCK) ON JTTM.JobTypeID = RM.JobTypeID
LEFT JOIN RequirementSkill RQS WITH (NOLOCK) ON RQS.RequirementID = rm.RequirementID  
OUTER APPLY (  
    SELECT TOP 1 RPLM.Points  
    FROM RequirementPriorityLocationMaster RPLM WITH (NOLOCK)  
    WHERE RPLM.LocationName LIKE ISNULL(RL.StateName, '') + '%'  
) AS LocationPoints  
WHERE RM.ClientID <> 110  AND RST.StatusID IN (1, 10)
AND (  
    ISNULL(  
        CASE  
            WHEN RM.CategoryID = 1 THEN 6 * 5  
            WHEN RM.CategoryID IN (2, 5, 8) THEN 6 * (5 - 1)  
            WHEN RM.CategoryID = 4 THEN 6 * (5 - 2)  
            WHEN RM.CategoryID = 3 THEN 6 * (5 - 3)  
            WHEN RM.CategoryID IN (6, 7) THEN 6 * (5 - 4)  
            ELSE 0  
        END, 0)  
    + ISNULL(  
        CASE  
            WHEN RR.BillRateFromClient > 50 THEN 3 * 5  
            WHEN RR.BillRateFromClient BETWEEN 40 AND 50 THEN 3 * (5 - 1)  
            WHEN RR.BillRateFromClient BETWEEN 30 AND 40 THEN 3 * (5 - 2)  
            WHEN RR.BillRateFromClient BETWEEN 25 AND 30 THEN 3 * (5 - 3)  
            WHEN RR.BillRateFromClient BETWEEN 15 AND 25 THEN 3 * (5 - 4)  
            ELSE 0  
        END, 0)  
    + ISNULL(  
        CASE  
            WHEN RR.BillRateFromClient > 0 THEN  
                CASE  
                    WHEN 100 - ROUND(RR.PayRateToCandidate * 100.0 / RR.BillRateFromClient, 1) > 35 THEN 3 * 5  
                    WHEN 100 - ROUND(RR.PayRateToCandidate * 100.0 / RR.BillRateFromClient, 1) BETWEEN 30 AND 35 THEN 3 * (5 - 1)  
                    WHEN 100 - ROUND(RR.PayRateToCandidate * 100.0 / RR.BillRateFromClient, 1) BETWEEN 25 AND 30 THEN 3 * (5 - 2)  
                    WHEN 100 - ROUND(RR.PayRateToCandidate * 100.0 / RR.BillRateFromClient, 1) BETWEEN 20 AND 25 THEN 3 * (5 - 3)  
                    WHEN 100 - ROUND(RR.PayRateToCandidate * 100.0 / RR.BillRateFromClient, 1) < 20 THEN 3 * (5 - 4)  
                    ELSE 0  
                END  
            ELSE 0  
        END, 0)  
    + ISNULL(ISNULL(LocationPoints.Points, 0), 0)  
    + ISNULL(  
        CASE  
            WHEN DATEDIFF(DAY, CLM.CreatedDate, GETDATE()) <= 182 THEN 6 * 5  
            WHEN DATEDIFF(DAY, CLM.CreatedDate, GETDATE()) <= 365 THEN 6 * 5  
            WHEN DATEDIFF(DAY, CLM.CreatedDate, GETDATE()) <= 730 THEN 6 * (5 - 2)  
            ELSE 6 * (5 - 1)  
        END, 0)  
    + ISNULL(  
        CASE  
            WHEN dbo.RemoveNonNumericCharacters(ISNULL(REPLACE(REPLACE(SUBSTRING(RM.RequirementDuration, PATINDEX('%[0-9]%', RM.RequirementDuration), 2), '-', ''), '+', ''), '0')) * 30 BETWEEN 1 AND 60 THEN 3  
            WHEN dbo.RemoveNonNumericCharacters(ISNULL(REPLACE(REPLACE(SUBSTRING(RM.RequirementDuration, PATINDEX('%[0-9]%', RM.RequirementDuration), 2), '-', ''), '+', ''), '0')) * 30 BETWEEN 61 AND 90 THEN 4  
            WHEN dbo.RemoveNonNumericCharacters(ISNULL(REPLACE(REPLACE(SUBSTRING(RM.RequirementDuration, PATINDEX('%[0-9]%', RM.RequirementDuration), 2), '-', ''), '+', ''), '0')) * 30 > 90 THEN 5  
            ELSE 0  
        END, 0)  
) BETWEEN 90 AND 100;

GO

