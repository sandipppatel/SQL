
CREATE PROCEDURE[Usp_SC_GetAll_RTN_CandidateJobActivityforDisplay]
-- =============================================
-- Author		: Sandip Patel.
-- Create date	: 11-12-2017 
-- Description	: Fetch records from [CandidateRequirementActivityTxn] like applied , saved and shared jobs.
-- Parameters  : EXEC [dbo].[Usp_SC_GetAll_RTN_CandidateJobActivityforDisplay] @CandidateID = 2516, @JobActivityTypeID = 5,@PageNo=1,@PageSize=10
-- =============================================
-- Add the parameters for the stored procedure here		

 --DECLARE		  
@CandidateID       INT = 0,
@JobActivityTypeID INT = 0,
@PageNo            INT = 1,
@PageSize          INT = 10
AS
     BEGIN
         BEGIN TRY
             ---SET NOCOUNT ON added to prevent extra result sets from
             SET NOCOUNT ON;
             
             DECLARE @FirstRec INT;
		     --IF @JobActivityTypeID = 5
       --          BEGIN
       --              SET @JobActivityTypeID = 0;
       --          END;
             SELECT @FirstRec = (@PageNo - 1) * @PageSize;
             IF OBJECT_ID('tempdb..#OpenRequirementIDs') IS NOT NULL
                 BEGIN
                     DROP TABLE #OpenRequirementIDs;
                 END;
             CREATE TABLE #OpenRequirementIDs(RequirementID INT);

             --==========================================================
             --Main Result based on created Date and Requirement Status
             --==========================================================
             ---- FIRST INSERT ALL OPEN REQUIREMENT 
             ---- REQ STATUS OPEN AND OPEN/SLOT OVER - ADDED BY NEHAL T - 05/11/2017

             INSERT INTO #OpenRequirementIDs
                    SELECT RequirementID
                    FROM RequirementStatusTxn WITH (NOLOCK)
                    WHERE StatusID = 1
				 UNION ALL
                    SELECT RST.RequirementID ---, RD.ModifiedDate, rm.CreatedDate
                    FROM RequirementStatusTxn RST WITH (NOLOCK)
                         INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID
                         INNER JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID
                    WHERE StatusID = 6
                          AND ISNULL(RD.ModifiedDate, rm.CreatedDate) > DATEADD(D, -15, GETDATE());

			-- Select * from #OpenRequirementIDs

             IF EXISTS
             (
                 SELECT 1
                 FROM [dbo].[CandidateRequirementActivityTxn] WITH (NOLOCK)
                 WHERE CandidateID = @CandidateID
                       AND ((@JobActivityTypeID > 0
                             AND JobActivityTypeID = @JobActivityTypeID)
                            OR (@JobActivityTypeID = 0
                                AND 1 = 1))
             )
                AND @JobActivityTypeID <> 1
                 BEGIN
                     SELECT RM.RequirementID,
                            RM.RequirementCode,
                            COALESCE(CM.CityName+', ', '')+COALESCE(SM.StateShortName+' ', '')+ISNULL(ZCM.ZIPCode, '') AS RequirementAddress,
                            JT.JobTitleText,
                            RD.CreatedDate,
                            RM.RequirementOpenDate,
                            LTRIM(RTRIM(REPLACE(RM.RequirementDuration, 'Perm', 'Permanent'))) AS RequirementDuration,
                            RR.BillRateFromClient,
                            RR.PayRateToCandidate,
                            RM.RequirementCloseTentativeDate,
                            RM.RequirementJobDescription,
                            REPLACE(REPLACE(REPLACE(REPLACE([dbo].[Udf_SC_StripHTML](RM.RequirementJobDescription), '&amp;', ''), '&nbsp;', ''), '\r\n', ''), '&rsquo;', '''') AS RequirementJobDescriptionText,
                            S.SelectionID,
                            COUNT(RM.RequirementID) OVER() AS TotalCount,
                    ZCM.Latitude,
                            ZCM.Longitude,
                            IsApplyThrough = (CASE
                                                  WHEN EXISTS
                                             (
                                                 SELECT 1
                                                 FROM CandidateRequirementActivityTxn CRA WITH (NOLOCK)
                                                 WHERE CRA.Requirementid = RM.RequirementID
                                                       AND Candidateid = @CandidateID
                                                       AND JobActivityTypeID = 1
                                             )
                                                  THEN 1
                                                  ELSE 0
                                              END),
                            IsSavedThrough = (CASE
                                                  WHEN EXISTS
                                             (
                                                 SELECT 1
                                                 FROM CandidateRequirementActivityTxn CRA WITH (NOLOCK)
                                                 WHERE CRA.Requirementid = RM.RequirementID
                                                       AND Candidateid = @CandidateID
                                                       AND JobActivityTypeID = 2
                                             )
                                                  THEN 1
                                                  ELSE 0
                                              END),
                            IsSharedThrough = (CASE
                                                   WHEN EXISTS
                                              (
                                                  SELECT 1
                                                  FROM CandidateRequirementActivityTxn CRA WITH (NOLOCK)
                                                  WHERE CRA.Requirementid = RM.RequirementID
                                                        AND Candidateid = @CandidateID
                                                        AND JobActivityTypeID = 3
                                              )
                                                   THEN 1
                                                   ELSE 0
                                               END),
                            IsViewedThrough = (CASE
                                                   WHEN EXISTS
                                              (
                                                  SELECT 1
                                                  FROM CandidateRequirementActivityTxn CRA WITH (NOLOCK)
                                                  WHERE CRA.Requirementid = RM.RequirementID
                                                        AND Candidateid = @CandidateID
                                                        AND JobActivityTypeID = 4
                                              )
                                                   THEN 1
                                                   ELSE 0
                                               END)
                            ,ViewedThroughDate =
                                CASE
                                    WHEN EXISTS (SELECT 1 FROM CandidateRequirementActivityTxn CRA WITH (NOLOCK) WHERE CRA.RequirementID = RM.RequirementID AND Candidateid = @CandidateID AND JobActivityTypeID = 4) 
                                        THEN (SELECT TOP 1 CONVERT(VARCHAR(19), CRA.JobActivityDate, 126) 
                                                FROM CandidateRequirementActivityTxn CRA WITH (NOLOCK) 
                                                WHERE CRA.RequirementID = RM.RequirementID AND CRA.CandidateID = @CandidateID AND CRA.JobActivityTypeID = 4 ORDER BY 1 DESC)
                                        ELSE NULL
                                END,
                            CASE
                                WHEN ACM.ActionID IN(1, 2)
                                THEN 'Application Received'
                                WHEN ACM.ActionID = 3
                                THEN 'Submission'
                                WHEN ACM.ActionID = 4
                                THEN 'Shortlisted'
                                WHEN ACM.ActionID = 5
                                THEN 'Interview'
                                WHEN ACM.ActionID = 6
                                THEN ACM.ActionName
                                WHEN ACM.ActionID = 7
                                THEN 'Hired'
                     --CASE WHEN OAM.HiringStatusID = 1  THEN 'On Boarding'
                     --  WHEN OAM.HiringStatusID = 2  THEN 'Hired' 
                     --  WHEN OAM.HiringStatusID = 3  THEN 'Not Hired' 
                     --  END
                                ELSE ''
                            END AS StatusName,
                            CTM.CategoryName,
                            (CASE
                                 WHEN DATEDIFF(MM, RM.CreatedDate, GETDATE()) > 12
                                 THEN CONVERT( VARCHAR(20), RM.CreatedDate, 107)
                                 WHEN DATEDIFF(MM, RM.CreatedDate, GETDATE()) > 8
                                 THEN '8 Months ago'
                                 WHEN DATEDIFF(MM, RM.CreatedDate, GETDATE()) > 6
                                 THEN '6 Months ago'
                                 WHEN DATEDIFF(MM, RM.CreatedDate, GETDATE()) > 4
                                 THEN '4 Months ago'
                                 WHEN DATEDIFF(MM, RM.CreatedDate, GETDATE()) > 2
                                 THEN '2 Months ago'
                                 WHEN DATEDIFF(MM, RM.CreatedDate, GETDATE()) > 1
                                 THEN '1 Month ago'
                                 WHEN DATEDIFF(DD, RM.CreatedDate, GETDATE()) > 15
                                 THEN '15 Days ago'
                                 WHEN DATEDIFF(DD, RM.CreatedDate, GETDATE()) > 7
                                 THEN '7 Days ago'
                                 WHEN DATEDIFF(DD, RM.CreatedDate, GETDATE()) > 1
                                 THEN '1 Day ago'
                                 WHEN DATEDIFF(DD, RM.CreatedDate, GETDATE()) <= 1
                                 THEN 'Today'
                             END) AS JobPostDuration,
                            ISNULL(UM.DisplayUserName, 'SourceAbled Team') AS DisplayUserName,
                            ISNULL(UM.UserEmail, 'contact@sourceabled.com') AS UserEmail,
                            CASE
                                WHEN ISNULL(UM.CellPhone, UM.WorkPhone) IS NULL
                                THEN '908-704-8843 ✖ '+LTRIM(STR(ISNULL(UM.Extension, '124')))
                                ELSE ISNULL(UM.CellPhone, UM.WorkPhone)
                            END Mobile,
                     (
                         SELECT [URLName]
                         FROM [dbo].[WebsiteURL]
                         WHERE [URLID] = 2
                     )+LTRIM(STR(RM.RequirementID))+'/' AS ShareUrl,
                            CM.CityName AS RequirementCityName,
                            SM.StateShortName AS RequirementState,
                            ZCM.ZIPCode AS RequirementZipcode
                        ,UPPER(ISNULL(NULLIF(RST.RequirementShiftTimingFrom, '') + ' To ' + RST.RequirementShiftTimingTo, '')) AS ShiftTimeOne
                        ,UPPER(ISNULL(NULLIF(RST.RequirementSecondShiftTimingFrom, '') + ' To ' + RST.RequirementSecondShiftTimingTo, '')) AS ShiftTimeTwo
                        ,UPPER(ISNULL(NULLIF(RST.RequirementThirdShiftTimingFrom, '') + ' To ' + RST.RequirementThirdShiftTimingTo, '')) AS ShiftTimeThree
                     FROM [dbo].[CandidateRequirementActivityTxn] BSM WITH (NOLOCK)
                          INNER JOIN RequirementMASter RM WITH (NOLOCK) ON bsm.RequirementID = rm.RequirementID
                          LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID
                          LEFT OUTER JOIN AddressMASter AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID
                          LEFT OUTER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID
                          LEFT OUTER JOIN CityMASter CM WITH (NOLOCK) ON ZCM.CityID = CM.CityID
                          LEFT OUTER JOIN StateMASter SM WITH (NOLOCK) ON CM.StateID = SM.StateID
                          LEFT OUTER JOIN JobTitleMASter JT WITH (NOLOCK) ON RM.JobTitleID = JT.JobTitleID
                          LEFT OUTER JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID
                          LEFT OUTER JOIN RequirementRate RR WITH (NOLOCK) ON RR.RequirementID = RM.RequirementID
                          LEFT OUTER JOIN RequirementShiftTimings RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID
                          LEFT OUTER JOIN Selection S WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
                                                                       AND S.CandidateID = @CandidateID
                          LEFT OUTER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
                          LEFT OUTER JOIN MultipleSelection MS WITH (NOLOCK) ON Ms.SelectionID = S.SelectionID
                                                                                AND MS.ActionTaken = SS.ActionID
                                                                                AND MS.ActionTaken = 7
                          LEFT OUTER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = Ms.MultipleSelectionID
                          LEFT OUTER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                          LEFT OUTER JOIN ActionMaster ACM WITH (NOLOCK) ON ACM.ActionID = SS.ActionID
                          LEFT OUTER JOIN CategoryMaster CTM WITH (NOLOCK) ON CTM.CategoryID = rm.CategoryID
                          LEFT OUTER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
                          LEFT OUTER JOIN UserMaster UM WITH (NOLOCK) ON RUT.TeamLead = um.UserID
                    WHERE BSM.CandidateID = @CandidateID
                           AND (JobActivityTypeID = @JobActivityTypeID
                           AND ((@JobActivityTypeID = 1
                                 AND 1 = 1)
                                OR (@JobActivityTypeID IN(2, 4)	
						  		  				  
                            --AND ((JobActivityTypeID in (1,2)
                            --     AND 1 = 1)
                            --    OR (JobActivityTypeID IN(4))                          
                          --AND EXISTS
                          --     (
                          --         SELECT 1
                          --         FROM #OpenRequirementIDs T
                          --         WHERE T.RequirementID = BSM.RequirementID
                          --     )
						 )))

                     ORDER BY BSM.CandidateRequirementActivityTxnID DESC
                     OFFSET @FirstRec ROWS FETCH NEXT @pageSize ROWS ONLY
                     OPTION(RECOMPILE);
                 END;
             ELSE
             IF EXISTS
             (
                 SELECT 1
                 FROM [dbo].Selection WITH (NOLOCK)
                 WHERE CandidateID = @CandidateID
             )
                AND @JobActivityTypeID in (1,6,7,8,9)
                 BEGIN
                     SELECT RM.RequirementID,
                            RM.RequirementCode,
                            COALESCE(CM.CityName+', ', '')+COALESCE(SM.StateShortName+' ', '')+ISNULL(ZCM.ZIPCode, '') AS RequirementAddress,
                            JT.JobTitleText,
                            RD.CreatedDate,
                            RM.RequirementOpenDate,
                            LTRIM(RTRIM(REPLACE(RM.RequirementDuration, 'Perm', 'Permanent'))) AS RequirementDuration,
                            RR.BillRateFromClient,
                            RR.PayRateToCandidate,
                            RM.RequirementCloseTentativeDate,
                            RM.RequirementJobDescription,
                            REPLACE(REPLACE(REPLACE(REPLACE([dbo].[Udf_SC_StripHTML](RM.RequirementJobDescription), '&amp;', ''), '&nbsp;', ''), '\r\n', ''), '&rsquo;', '''') AS RequirementJobDescriptionText,
                            S.SelectionID,
                            COUNT(RM.RequirementID) OVER() AS TotalCount,
                            ZCM.Latitude,
                            ZCM.Longitude,
                            IsApplyThrough = (CASE
                                                  WHEN EXISTS
                                             (
                                                 SELECT 1
                                                 FROM CandidateRequirementActivityTxn CRA WITH (NOLOCK)
                                                 WHERE CRA.Requirementid = RM.RequirementID
                                                       AND Candidateid = @CandidateID
                                                       AND JobActivityTypeID = 1
                                             )
                                                  THEN 1
                                                  ELSE 0
                                              END),
                            IsSavedThrough = (CASE
                                                  WHEN EXISTS
                                             (
                                                 SELECT 1
                                                 FROM CandidateRequirementActivityTxn CRA WITH (NOLOCK)
                                                 WHERE CRA.Requirementid = RM.RequirementID
                                                       AND Candidateid = @CandidateID
                                                       AND JobActivityTypeID = 2
                                             )
                                                  THEN 1
                                                  ELSE 0
                                              END),
                            IsSharedThrough = (CASE
                                                   WHEN EXISTS
                                              (
                                                  SELECT 1
                                                  FROM CandidateRequirementActivityTxn CRA WITH (NOLOCK)
                                                  WHERE CRA.Requirementid = RM.RequirementID
                                                        AND Candidateid = @CandidateID
                                                        AND JobActivityTypeID = 3
                                              )
                                                   THEN 1
                                                   ELSE 0
                                               END),
                            IsViewedThrough = 
                                (CASE WHEN EXISTS ( SELECT 1 FROM CandidateRequirementActivityTxn CRA WITH (NOLOCK) WHERE CRA.Requirementid = RM.RequirementID AND Candidateid = @CandidateID AND JobActivityTypeID = 4)
                                                   THEN 1
                                                   ELSE 0
                                               END)
                            ,ViewedThroughDate =
     CASE
                WHEN EXISTS (SELECT 1 FROM CandidateRequirementActivityTxn CRA WITH (NOLOCK) WHERE CRA.RequirementID = RM.RequirementID AND Candidateid = @CandidateID AND JobActivityTypeID = 4) 
                                        THEN (SELECT TOP 1 CONVERT(VARCHAR(19), CRA.JobActivityDate, 126) 
                                                FROM CandidateRequirementActivityTxn CRA WITH (NOLOCK) 
                                                WHERE CRA.RequirementID = RM.RequirementID AND CRA.CandidateID = @CandidateID AND CRA.JobActivityTypeID = 4 ORDER BY 1 DESC)
                                        ELSE NULL
                                END,
                            CASE
                                WHEN ACM.ActionID IN(1, 2)
                                THEN 'Application Received'
                                WHEN ACM.ActionID = 3
                                THEN 'Submission'
                                WHEN ACM.ActionID = 4
                                THEN 'Shortlisted'
                                WHEN ACM.ActionID = 5
                                THEN 'Interview'
                                WHEN ACM.ActionID = 6
                                THEN ACM.ActionName
                                WHEN ACM.ActionID = 7
                                THEN 'Hired'
                     --CASE WHEN OAM.HiringStatusID = 1  THEN 'On Boarding'
                     --  WHEN OAM.HiringStatusID = 2  THEN 'Hired' 
                     --  WHEN OAM.HiringStatusID = 3  THEN 'Not Hired' 
                     --  END
                                ELSE ''
                            END AS StatusName,
							 CASE
                                
                                WHEN ACM.ActionID = 7
                                THEN 
									 CASE WHEN OAM.HiringStatusID = 1  THEN 'On Boarding'
									   WHEN OAM.HiringStatusID = 2  THEN 'Hired' 
									   WHEN OAM.HiringStatusID = 3  THEN 'Not Hired' 
									   END
                                ELSE ''
                            END AS CandidateJobStatus,
                            CTM.CategoryName,
                            (CASE
                                 WHEN DATEDIFF(MM, RM.CreatedDate, GETDATE()) > 12
                                 THEN CONVERT( VARCHAR(20), RM.CreatedDate, 107)
                                 WHEN DATEDIFF(MM, RM.CreatedDate, GETDATE()) > 8
                                 THEN '8 Months ago'
                                 WHEN DATEDIFF(MM, RM.CreatedDate, GETDATE()) > 6
                                 THEN '6 Months ago'
                                 WHEN DATEDIFF(MM, RM.CreatedDate, GETDATE()) > 4
                                 THEN '4 Months ago'
                                 WHEN DATEDIFF(MM, RM.CreatedDate, GETDATE()) > 2
                                 THEN '2 Months ago'
                                 WHEN DATEDIFF(MM, RM.CreatedDate, GETDATE()) > 1
                                 THEN '1 Month ago'
                                 WHEN DATEDIFF(DD, RM.CreatedDate, GETDATE()) > 15
                                 THEN '15 Days ago'
                                 WHEN DATEDIFF(DD, RM.CreatedDate, GETDATE()) > 7
                                 THEN '7 Days ago'
                                 WHEN DATEDIFF(DD, RM.CreatedDate, GETDATE()) > 1
                                 THEN '1 Day ago'
                                 WHEN DATEDIFF(DD, RM.CreatedDate, GETDATE()) <= 1
                                 THEN 'Today'
                             END) AS JobPostDuration,
                            ISNULL(UM.DisplayUserName, 'SourceAbled Team') AS DisplayUserName,
                            ISNULL(UM.UserEmail, 'contact@sourceabled.com') AS UserEmail,
                            CASE
                                WHEN ISNULL(UM.CellPhone, UM.WorkPhone) IS NULL
                 THEN '908-704-8843 ✖ '+LTRIM(STR(ISNULL(UM.Extension, '124')))
                                ELSE ISNULL(UM.CellPhone, UM.WorkPhone)
                            END Mobile,
                     (
                         SELECT [URLName]
                         FROM [dbo].[WebsiteURL]
                         WHERE [URLID] = 2
                     )+LTRIM(STR(RM.RequirementID))+'/' AS ShareUrl,
                            CM.CityName AS RequirementCityName,
                            SM.StateShortName AS RequirementState,
                            ZCM.ZIPCode AS RequirementZipcode,
							RM.ClientID,
							CLM.ClientName
                            ,UPPER(ISNULL(NULLIF(RST.RequirementShiftTimingFrom, '') + ' To ' + RST.RequirementShiftTimingTo, '')) AS ShiftTimeOne
                            ,UPPER(ISNULL(NULLIF(RST.RequirementSecondShiftTimingFrom, '') + ' To ' + RST.RequirementSecondShiftTimingTo, '')) AS ShiftTimeTwo
                            ,UPPER(ISNULL(NULLIF(RST.RequirementThirdShiftTimingFrom, '') + ' To ' + RST.RequirementThirdShiftTimingTo, '')) AS ShiftTimeThree 
                     FROM [dbo].Selection S WITH (NOLOCK)
                          INNER JOIN RequirementMASter RM WITH (NOLOCK) ON S.RequirementID = rm.RequirementID
                          LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID
                          LEFT OUTER JOIN AddressMASter AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID
                          LEFT OUTER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID
                          LEFT OUTER JOIN CityMASter CM WITH (NOLOCK) ON ZCM.CityID = CM.CityID
                          LEFT OUTER JOIN StateMASter SM WITH (NOLOCK) ON CM.StateID = SM.StateID
                          LEFT OUTER JOIN JobTitleMASter JT WITH (NOLOCK) ON RM.JobTitleID = JT.JobTitleID
                          LEFT JOIN JobTypeMaster JTM WITH (NOLOCK) ON JTM.JobTypeID = RM.JobTypeID
                          LEFT OUTER JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID
                          LEFT OUTER JOIN RequirementRate RR WITH (NOLOCK) ON RR.RequirementID = RM.RequirementID
                          LEFT OUTER JOIN RequirementShiftTimings RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID
                          LEFT OUTER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
                          LEFT OUTER JOIN MultipleSelection MS WITH (NOLOCK) ON Ms.SelectionID = S.SelectionID
                                                                                AND MS.ActionTaken = SS.ActionID
                                                                                AND MS.ActionTaken = 7
                          LEFT OUTER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = Ms.MultipleSelectionID
                          LEFT OUTER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                          LEFT OUTER JOIN ActionMaster ACM WITH (NOLOCK) ON ACM.ActionID = SS.ActionID
                          LEFT OUTER JOIN CategoryMaster CTM WITH (NOLOCK) ON CTM.CategoryID = rm.CategoryID
                          LEFT OUTER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
                          LEFT OUTER JOIN UserMaster UM WITH (NOLOCK) ON RUT.TeamLead = um.UserID
						  LEFT OUTER JOIN ClientMaster CLM WITH (NOLOCK) ON RM.ClientID = CLM.ClientID
                     WHERE S.CandidateID = @CandidateID
				 AND  ((@JobActivityTypeID = 1 and 1=1)
				    						 OR (@JobActivityTypeID = 6 and exists 
					   (select 1 FROM Selection sa WITH (NOLOCK) 
						  INNER JOIN MultipleSelection MS WITH(NOLOCK) ON SA.SelectionID = ms.SelectionID
						  INNER JOIN SingleSelection SS WITH(NOLOCK) ON SS.SelectionID = Ms.SelectionID
   where sa.CandidateID = s.CandidateID and Ms.ActionTaken = 5 and SS.ActionID = 5 AND S.RequirementID = sa.RequirementID
))
						 OR (@JobActivityTypeID = 7 and exists 
					   (select 1 FROM Selection sa WITH (NOLOCK) 
						  INNER JOIN MultipleSelection MS WITH(NOLOCK) ON SA.SelectionID = ms.SelectionID
						  INNER JOIN SingleSelection SS WITH(NOLOCK) ON SS.SelectionID = Ms.SelectionID
     where sa.CandidateID = s.CandidateID and Ms.ActionTaken = 6 and SS.ActionID = 6 AND S.RequirementID = sa.RequirementID
))
						 OR (@JobActivityTypeID = 8 and exists 
					   (select 1  FROM Selection sa WITH (NOLOCK) inner join MultipleSelection MS WITH(NOLOCK) ON SA.SelectionID = ms.SelectionID
					   inner join OfferAcceptedTXN oat WITH(NOLOCK) ON oat.MultipleSelectionID = ms.MultipleSelectionID
					   INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
					   INNER JOIN SingleSelection SS WITH(NOLOCK) ON SA.SelectionID = SS.SelectionID
     where sa.CandidateID = s.CandidateID and Ms.ActionTaken = 7 AND OAM.HiringStatusID = 1
	   AND SS.ActionID = 7 AND S.RequirementID = sa.RequirementID
))

						 OR (@JobActivityTypeID = 9 and exists 
					   (select 1  FROM Selection sa WITH (NOLOCK) inner join MultipleSelection MS WITH(NOLOCK) ON SA.SelectionID = ms.SelectionID
					   inner join OfferAcceptedTXN oat WITH(NOLOCK) ON oat.MultipleSelectionID = ms.MultipleSelectionID
					   INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
					   INNER JOIN SingleSelection SS WITH(NOLOCK) ON SA.SelectionID = SS.SelectionID
     where sa.CandidateID = s.CandidateID and Ms.ActionTaken = 7 AND OAM.HiringStatusID = 2
	   AND SS.ActionID = 7 AND S.RequirementID = sa.RequirementID
))
				 )
                     ORDER BY S.SelectionDate DESC
                     OFFSET @FirstRec ROWS FETCH NEXT @pageSize ROWS ONLY
                     OPTION(RECOMPILE);
                 END;
             ELSE
                 BEGIN
                     SELECT *
                     FROM dbo.UDF_SC_GetSPStatusAndMessage(0, 138);
                     RETURN;
                 END;;
				 DROP TABLE #OpenRequirementIDs;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
             SELECT *
             FROM dbo.UDF_SC_GetSPStatusAndMessage(0, 215);
         END CATCH;
     END;

GO

