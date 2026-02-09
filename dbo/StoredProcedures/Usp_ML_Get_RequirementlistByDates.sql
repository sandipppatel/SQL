CREATE PROCEDURE [Usp_ML_Get_RequirementlistByDates]
-- =============================================
-- Author		: Mohil Takkar and Sandip Patel
-- Create date	: 10-Sep-2020
-- Description	: Get All Recent Requirements by data range 
-- Parameters	: 

/*
EXEC Usp_ML_Get_RequirementlistByDates
@CreatedDate = '2020-09-16 00:00:39',
@ModifiedDateLower = '2020-09-15 00:00:39',
@ModifiedDateUpper = '2020-09-19 00:00:39'
*/

-- =============================================
@CreatedDate       DATETIME = NULL,
@ModifiedDateLower DATETIME = NULL,
@ModifiedDateUpper DATETIME = NULL
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @ActiveFiledPos INT= 0, @StartDate DATETIME= DATEADD(wk, DATEDIFF(wk, 0, GETDATE()), 0), @EndDate DATETIME= DATEADD(wk, DATEDIFF(wk, 0, GETDATE()), 5);
             SELECT S.RequirementID,
                    COUNT(0) AS ActiveFiledPos
             INTO #ActiveFiledPos
             FROM Selection S WITH (NOLOCK)
                  INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
                  INNER JOIN OfferAcceptedTXN OTXN WITH (NOLOCK) ON OTXN.MultipleSelectionID = MS.MultipleSelectionID
                  INNER JOIN EmploymentOfferAcceptedTXN EOTXN WITH (NOLOCK) ON EOTXN.OfferAcceptedTXNID = OTXN.OfferAcceptedTXNID
                  INNER JOIN Employment E ON E.EmploymentOATXNID = EOTXN.EmploymentOATXNID
                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID
             WHERE RM.RequirementID IN
             (
                 SELECT s.RequirementID
                 FROM Selection S WITH (NOLOCK)
                      INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
                 WHERE MS.ActionTakenDate BETWEEN @StartDate AND @EndDate
             )
             GROUP BY S.RequirementID;
             SELECT rm.RequirementID,
                    jtm.JobTitleText AS JobTitle,
                    jtm2.JobTypeText AS JobType,
                    rm.IsRemoteLocation,
                    vm.VisaName AS VisaStatus,
                    rm.RequirementJobDescription,
                    rm.ActualRequirement,
                    REVERSE(STUFF(REVERSE(CONCAT(CASE
                                                     WHEN rs.MandatorySkill1 IS NULL
                                                     THEN ''
                                                     ELSE rs.MandatorySkill1+', '
                                                 END,
                                                 CASE
                                                     WHEN rs.MandatorySkill2 IS NULL
                                                     THEN ''
                                                     ELSE rs.MandatorySkill2+', '
                                                 END,
                                                 CASE
                                                     WHEN rs.MandatorySkill3 IS NULL
                                                     THEN ''
                                                     ELSE rs.MandatorySkill3+', '
                                                 END,
                                                 CASE
                                                     WHEN rs.MandatorySkill4 IS NULL
                                                     THEN ''
                                                     ELSE rs.MandatorySkill4+', '
                                                 END)), 1, 2, '')) AS RequirementSkills,
                    STUFF(
                         (
                             SELECT DISTINCT
                                    ', '+zm.ZIPCode
                             FROM dbo.RequirementMaster rm2 WITH (NOLOCK)
                                  LEFT JOIN dbo.RequirementLocation rl WITH (NOLOCK) ON rm2.RequirementID = rl.RequirementID
                                  LEFT JOIN dbo.RequirementOtherLocation rol WITH (NOLOCK) ON rm2.RequirementID = rol.RequirementID
                                  LEFT JOIN dbo.AddressMaster am WITH (NOLOCK) ON rl.AddressID = am.AddressID
                                                                                  OR rol.AddressID = am.AddressID
                                  LEFT JOIN dbo.ZIPCodeMaster zm WITH (NOLOCK) ON am.ZIPCodeID = zm.ZIPCodeID
                             WHERE rm.RequirementID = rm2.RequirementID
                             FOR XML PATH('')
                         ), 1, 1, '') AS RequirementZIPCode,
                    rm.CreatedDate,
                    rm.ModifiedDate
             FROM dbo.RequirementMaster rm WITH (NOLOCK)
                  LEFT JOIN dbo.JobTitleMaster jtm WITH (NOLOCK) ON rm.JobTitleID = jtm.JobTitleID
                  LEFT JOIN dbo.JobTypeMaster jtm2 WITH (NOLOCK) ON rm.JobTypeID = jtm2.JobTypeID
                  LEFT JOIN dbo.RequirementVisa rv WITH (NOLOCK) ON rm.RequirementID = rv.RequirementID
                  LEFT JOIN dbo.VisaMaster vm WITH (NOLOCK) ON rv.VisaID = vm.VisaID
                  LEFT JOIN dbo.RequirementSkill rs WITH (NOLOCK) ON rm.RequirementID = rs.RequirementID
                  LEFT JOIN dbo.RequirementStatusTxn rst WITH (NOLOCK) ON rs.RequirementID = rst.RequirementID
             WHERE((@CreatedDate IS NULL
                    AND 1 = 1)
                   OR (@CreatedDate IS NOT NULL
                       AND rm.CreatedDate > @CreatedDate))
                  OR ((@ModifiedDateUpper IS NULL
                       AND 1 = 1)
                      OR (@ModifiedDateUpper IS NOT NULL
                          AND rm.ModifiedDate BETWEEN @ModifiedDateLower AND @ModifiedDateUpper))
                  AND rst.StatusID IN(1, 6, 11)
			   AND RM.ClientID <> 110
                  AND RM.RequirementID <> 40074
                  AND jtm.JobtitleID <> 16309
                  AND (rm.PositionsOpened - ISNULL(
                                                  (
                                                      SELECT T.ActiveFiledPos
                                                      FROM #ActiveFiledPos T
                                                      WHERE T.RequirementID = Rm.RequirementID
                                                  ), 0)) >= 1
             ORDER BY rm.CreatedDate DESC;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

