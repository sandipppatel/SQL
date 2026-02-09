CREATE PROCEDURE [Usp_Employee_Anniversary] 
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 10-03-2016
-- Description	: For Employee Anniversary Program
-- Parameters	: Exec [Usp_Employee_Anniversary] 
-- =============================================
AS
     BEGIN
         BEGIN TRY
             SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
             SET NOCOUNT ON;
             SELECT OAM.OfferAcceptedID,
                    CM.CandidateID,
                    ISNULL(NULLIF(CONCAT(FirstName, ' ', NULLIF(CONCAT(LastName, ' '), ' ')), ''), cm.Email) AS CandidateName,
                    CM.Email,
                    CM.Home,
                    CM.Mobile,
                    CTM.CityName+','+STM.StateShortName AS Location,
                    Years = CASE
                                WHEN DATEDIFF(yyyy, OfferAcceptedStartDate, GETDATE()) = 1
                                THEN STR(DATEDIFF(yyyy, OfferAcceptedStartDate, GETDATE()))+'st Anniversary'
                                ELSE CASE
                                         WHEN DATEDIFF(yyyy, OfferAcceptedStartDate, GETDATE()) = 2
                                         THEN STR(DATEDIFF(yyyy, OfferAcceptedStartDate, GETDATE()))+'nd Anniversary'
                                         ELSE CASE
                                                  WHEN DATEDIFF(yyyy, OfferAcceptedStartDate, GETDATE()) = 3
                                                  THEN STR(DATEDIFF(yyyy, OfferAcceptedStartDate, GETDATE()))+'rd Anniversary'
                                                  ELSE STR(DATEDIFF(yyyy, OfferAcceptedStartDate, GETDATE()))+'th Anniversary'
                                              END
                                     END
                            END,
                    CONVERT( VARCHAR(10), OAM.OfferAcceptedStartDate, 101) AS StartDate,
                    CONVERT( VARCHAR(10), OAM.OfferAcceptedEndDate, 101) AS EndDate,
                    CLM.ClientName
             FROM MultipleSelection MS WITH (NOLOCK)
                  INNER JOIN SingleSelection SS WITH (NOLOCK) ON ss.SelectionID = Ms.SelectionID
                  INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = Ms.SelectionID
                  INNER JOIN OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
                  INNER JOIN OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                  INNER JOIN HiringStatusMaster AS HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID
                  INNER JOIN CandidateMaster CM WITH (NOLOCK) ON S.CandidateID = CM.CandidateID
                  LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
                  LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
                  INNER JOIN CandidateContactTxn CCTX WITH (NOLOCK) ON CCTX.CandidateID = CM.CandidateID
                  INNER JOIN AddressMaster ADM WITH (NOLOCK) ON ADM.AddressID = CCTX.AddressID
                  INNER JOIN ZIPCodeMaster ZM WITH (NOLOCK) ON ZM.ZIPCodeID = ADM.ZIPCodeID
                  INNER JOIN CityMaster CTM WITH (NOLOCK) ON CTM.CityID = ZM.CityID
                  INNER JOIN StateMaster STM WITH (NOLOCK) ON STM.StateID = CTM.StateID
                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID
                  INNER JOIN ClientMaster CLM WITH (NOLOCK) ON CLM.ClientID = RM.ClientID
             WHERE SS.ActionID = 7
                   AND Ms.ActionTaken = 7
                   AND OAM.HiringStatusID = 2
                   AND EPSD.EmploymentProjectStatusMasterID = 1
                   AND DATEPART(mm, OAM.OfferAcceptedStartDate) = DATEPART(mm, GETDATE())
                   --AND	DATEPART(dd,Getdate())	 = CASE WHEN (datepart(yyyy,OAM.OfferAcceptedStartDate) % 4 = 0) and (datepart(yyyy,OAM.OfferAcceptedStartDate) % 100 != 0) or (datepart(yyyy,OAM.OfferAcceptedStartDate) % 400 = 0) THEN  
                   --		datepart(day,OAM.OfferAcceptedStartDate -2) 						
                   --	ELSE  DATEPART(dd,OAM.OfferAcceptedStartDate-1)
                   --	END
                   AND DATEPART(dd, GETDATE()) = CASE
                                                     WHEN(DATEPART(yyyy, OAM.OfferAcceptedStartDate) % 4 = 0)
                                                     THEN CASE
                                                              WHEN(DATEPART(yyyy, OAM.OfferAcceptedStartDate) % 100 = 0)
                                                              THEN CASE
                                                                       WHEN(DATEPART(yyyy, OAM.OfferAcceptedStartDate) % 400 = 0)
                                                                       THEN  ----- Leap Year
                                                                   CASE
                                                                       WHEN DATEPART(mm, OAM.OfferAcceptedStartDate) = 3
                                                                            AND DATEPART(dd, OAM.OfferAcceptedStartDate) = 29
                                                                       THEN 28
                                                                       ELSE DATEPART(dd, OAM.OfferAcceptedStartDate - 1)
                                                                   END
                                                                       ELSE	
                                                                   ----- Year
                                                                   DATEPART(dd, OAM.OfferAcceptedStartDate - 1)
                                                                   END
                                                              ELSE----- Leap Year
                                                          CASE
                                                              WHEN DATEPART(mm, OAM.OfferAcceptedStartDate) = 3
                                                                   AND DATEPART(dd, OAM.OfferAcceptedStartDate) = 29
                                                              THEN 28
                                                              ELSE DATEPART(dd, OAM.OfferAcceptedStartDate - 1)
                                                          END
                                                          END
                                                     ELSE  
                                                 ----- Year
                                                 DATEPART(dd, OAM.OfferAcceptedStartDate - 1)
                                                 END
                   AND DATEDIFF(yyyy, OAM.OfferAcceptedStartDate, GETDATE()) >= 1;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

