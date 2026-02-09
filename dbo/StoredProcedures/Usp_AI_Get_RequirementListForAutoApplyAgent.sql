

CREATE PROCEDURE [dbo].[Usp_AI_Get_RequirementListForAutoApplyAgent]
-- =============================================
-- Author      : Sunil Jadhav
-- Create date : 11-Nov-2025
-- Description : Get List of requirements whose status is Open for AutoApplyAgent
-- Parameters  : EXEC dbo.[Usp_AI_Get_RequirementListForAutoApplyAgent]
-- =============================================
-- Change History
-- Sr.No   Name          Date          Change
-- =============================================
AS
BEGIN
    BEGIN TRY
        SET NOCOUNT ON;

        ;WITH Reql AS (
            SELECT TOP 100 
                RM.RequirementID,
                RM.CompanyID
            FROM DBO.RequirementMaster RM WITH (NOLOCK)
            INNER JOIN RequirementDates RD WITH (NOLOCK) 
                ON RD.RequirementID = RM.RequirementID
            LEFT JOIN RequirementUserTxn rmTxn WITH (NOLOCK) 
                ON rmTxn.RequirementID = RM.RequirementID
            LEFT JOIN UserMaster UAM WITH (NOLOCK) 
                ON UAM.UserID = rmTxn.AccountManager
            LEFT JOIN UserMaster UTL WITH (NOLOCK) 
                ON UTL.UserID = rmTxn.TeamLead
            LEFT JOIN UserMaster USDM WITH (NOLOCK) 
                ON USDM.UserID = rmTxn.SDMID
            LEFT JOIN RequirementStatusTxn RST WITH (NOLOCK) 
                ON RST.RequirementID = RM.RequirementID
            LEFT JOIN StatusMaster SM WITH (NOLOCK) 
                ON SM.StatusID = RST.StatusID
            LEFT JOIN ClientMaster CM WITH (NOLOCK) 
                ON CM.ClientID = RM.ClientID
            LEFT JOIN MSPMaster MSP WITH (NOLOCK) 
                ON MSP.MSPMasterID = CM.MSPMasterID
            LEFT JOIN CategoryMaster CAT WITH (NOLOCK) 
                ON CAT.CategoryID = RM.CategoryID
            LEFT JOIN ClubMaster Club WITH (NOLOCK) 
                ON Club.ClubID = CAT.ClubID
            LEFT JOIN CountryMaster CNT WITH (NOLOCK) 
                ON CNT.CountryID = RM.CountryID
            WHERE 
                SM.StatusID IN (1)
                AND IsTLApproved = 1
                AND RM.RequirementJobDescription IS NOT NULL
                AND EXISTS (
                    SELECT 1 
                    FROM [AIDataLake].[dbo].[RequirementsMetaData] AI WITH (NOLOCK)
                    WHERE AI.RequirementID = RM.RequirementID
                      AND AI.SourceID IN (1, 2)
                )
				AND NOT EXISTS (SELECT 1 FROM [AutoApplyAgent] 
				        WIth (NOLOCK) WHERE RequirementID = RM.RequirementID )
        ),
        ToInsert AS (
            SELECT TOP 20
                R.RequirementID,
                GETDATE() AS CreatedDate,
                CASE 
                    WHEN R.CompanyID = 1 THEN 1
                    WHEN R.CompanyID = 14 THEN 2
                    ELSE 0 
                END AS SourceID
            FROM Reql AS R
            ORDER BY R.RequirementID DESC
        )
        INSERT INTO [AutoApplyAgent] (RequirementID, CreatedDate, SourceID)
        OUTPUT inserted.RequirementID, inserted.SourceID
        SELECT 
            RequirementID,
            CreatedDate,
            SourceID
        FROM ToInsert;

    END TRY
    BEGIN CATCH
        EXEC dbo.Usperrorhandling;
    END CATCH;
END;

GO

