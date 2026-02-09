CREATE PROCEDURE [Usp_ML_Get_PastRequirementsByClientID]
-- =============================================
-- Author		: Sandip Patel.
-- Create date	: 06-Jan-2021
-- Description	: Get All Client Wise Requirement Records
-- Parameters	: Exec [Usp_ML_Get_PastRequirementsByClientID]  21541
-- =============================================
@ClientID INT = NULL
AS
     BEGIN
         SET NOCOUNT ON;
         BEGIN TRY
             SELECT CLM.ClientID,
                    CLM.ClientName,
                    JTM.JobTitleID,
                    JTM.JobTitleText,
                    COUNT(RM.RequirementID) TotalRequirements,
                    YEAR(RD.CreatedDate) Year,
                    MONTH(RD.CreatedDate) Month,
                    SM.StateName,
                    CM.CityName
             FROM RequirementMaster RM WITH (NOLOCK)
                  INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
                  INNER JOIN JobTypeMaster JT WITH (NOLOCK) ON JT.JobTypeID = RM.JobTypeID
                  LEFT JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID
                  LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID
                  LEFT OUTER JOIN AddressMASter AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID
                  LEFT OUTER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID
                  LEFT OUTER JOIN CityMASter CM WITH (NOLOCK) ON ZCM.CityID = CM.CityID
                  LEFT OUTER JOIN StateMASter SM WITH (NOLOCK) ON CM.StateID = SM.StateID
                  LEFT OUTER JOIN ClientMaster CLM WITH (NOLOCK) ON CLM.ClientID = RM.ClientId
                  LEFT OUTER JOIN CategoryMaster CTM WITH (NOLOCK) ON CTM.CategoryID = RM.CategoryID
             WHERE RD.CreatedDate IS NOT NULL
                   AND CLM.ClientID =  @ClientID
             GROUP BY YEAR(RD.CreatedDate),
                      MONTH(RD.CreatedDate),
                      CLM.ClientID,
                      CLM.ClientName,
                      JTM.JobTitleID,
                      JTM.JobTitleText,
                      SM.StateName,
                      CM.CityName
             ORDER BY YEAR(RD.CreatedDate),
                      MONTH(RD.CreatedDate);
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

