
-------------------------------------------------------------------------------
CREATE PROCEDURE [Usp_Get_HiredCandidateDocuSign] 

/*
	Author		:	Vaibhavi Raval
	Update date	:	07-Aug-2018
	Description	:	Get Hired Candidate list for docusign
	Parameters	:
 	Exec [Usp_Get_HiredCandidateDocuSign] 937767  -- N'2016-10-01',N'2016-10-31'
 	Update By	:   Nevish Jariwala (06-Dec-2018)
	Revised By  :   Vaibhavi Raval on 16 Jun 2022 - To fix issue of getting on which requirement candidate hired last for envelope,
					changed order by statement
*/

--Declare
@CandidateID INT      = NULL,
@StartDate   DATETIME = NULL, -- '2016-01-01 00:00:00.000'
@EndDate     DATETIME = NULL, -- '2016-12-01 00:00:00.000'
@CompanyID INT = 1
AS
     BEGIN
         BEGIN TRY
             --SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
             SET NOCOUNT ON;
             --IF(@StartDate IS NULL)
             --    BEGIN
             --        SET @StartDate = DATEADD(dd, 0, DATEDIFF(dd, 0, GETDATE()));
             --    END;
             --IF(@EndDate IS NULL)
             --    BEGIN
             --        SET @EndDate = GETDATE();
             --    END;
             ------(2 = Hired)      
			 DECLARE @HREmail VARCHAR(255)=''
			 select @HREmail=KeyValue from AppConfig WITH(NOLOCK) WHERE KeyText='RCI.Common.HR' AND CompanyID=@CompanyID
			        
             SELECT ISNULL(NULLIF(CONCAT(FirstName, ' ', NULLIF(CONCAT(LastName, ' '), ' '), ' - ',RM.RequirementCode), ''), cm.Email) AS CandidateName,
                    CC.CandidateID,
				CONCAT(CC.CandidateID, ' - ', RM.RequirementID) AS CRID,
                    CC.Email,
				CC.Email AS ActualEmail,
                    CC.SSN,
                    CC.Birthdate,
                    OAM.OfferAcceptedStartDate AS StartDate,
                    OAM.OfferAcceptedEndDate AS EndDate,
                    CM.ClientName,
				RM.RequirementID,
				AdditionalEmails = STUFF(
                                    (
                                        SELECT ','+CONVERT( VARCHAR(1300), AdditionalEmail)
                                        FROM dbo.CandidateAdditionalEmail WITH (NOLOCK)
                                        WHERE CandidateID = CC.CandidateID
                                        FOR XML PATH('')
                                    ), 1, 1, '')
				 ,FromEmailID=CASE WHEN FEM.FromEmailID IS NULL THEN 22 ELSE FEM.FromEmailID END
				 ,SenderEmail=CASE WHEN FEM.Email IS NULL THEN @HREmail ELSE FEM.Email END
             FROM OfferAcceptedMaster OAM WITH (NOLOCK)
                  INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                  INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID
                  INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID
                  INNER JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID
                  INNER JOIN CandidateMaster CC WITH (NOLOCK) ON CC.CandidateID = S.CandidateID
                  INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
                  INNER JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID
                  INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
                  LEFT JOIN Employment E WITH (NOLOCK) ON EOATXN.EmploymentOATXNID = E.EmploymentOATXNID
				  LEFT JOIN ClientFromEmailTxn CFT WITH(NOLOCK) ON CFT.ClientID=CM.ClientID
				  LEFT JOIN FromEmailMaster FEM WITH(NOLOCK) ON FEM.FromEmailID=CFT.FromEmailID AND FEM.ISActive=1 AND FEM.IsClientEmail=1
             WHERE((@StartDate IS NOT NULL
                    AND @EndDate IS NOT NULL)
                   AND (CAST(ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) BETWEEN CAST(ISNULL(@StartDate, ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate)) AS DATE) AND CAST(ISNULL(@EndDate, ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate)) AS DATE)
                        AND OAM.HiringStatusID = 1)
                   OR (@StartDate IS NULL
                       AND @EndDate IS NULL
                       AND 1 = 1))
                  AND OAM.HiringStatusID = 1
                  AND SS.ActionID = 7
                  AND Ms.ActionTaken = 7
                 -- AND CM.ClientID <> 110
			   AND CC.CompanyID = @CompanyID
                  AND ((@CandidateID IS NOT NULL
               AND CC.CandidateID = @CandidateID)
                       OR (@CandidateID IS NULL
                           AND 1 = 1)) ORDER BY EOATXN.EmploymentOATXNID DESC;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

