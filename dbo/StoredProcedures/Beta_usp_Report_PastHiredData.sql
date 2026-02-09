CREATE PROCEDURE [Beta_usp_Report_PastHiredData]
-- =============================================
-- Author		: sandip aptel
-- Create date	: 24-03-2020
-- Description	: Fetch Past Hired Candidate List for generating a Report by Mehule
--Parameters	: Exec [Beta_usp_Report_PastHiredData]  
-- =============================================
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             IF EXISTS
             (
                 SELECT 1
                 FROM Selection S WITH (NOLOCK)
                      INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
                      INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = S.CandidateID
                      INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
                      INNER JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID
                      INNER JOIN JobTitleMaster jtm WITH (NOLOCK) ON jtm.JobTitleID = RM.JobTitleID
                      INNER JOIN ClientMaster CL WITH (NOLOCK) ON RM.ClientID = CL.ClientID
                      INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
                      INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
                      INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                      LEFT JOIN [dbo].CandidateResume CR WITH (NOLOCK) ON CR.CandidateID = CM.CandidateID
                      LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOTxn WITH (NOLOCK) ON EOTxn.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
                      INNER JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID
                      LEFT JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOTxn.EmploymentOATXNID
                      LEFT JOIN CandidateContactTxn CCTX WITH (NOLOCK) ON CCTX.CandidateID = CM.CandidateID --Change made by Nehal
                      LEFT OUTER JOIN Employment E WITH (NOLOCK) ON EOTxn.EmploymentOATXNID = E.EmploymentOATXNID
                      LEFT OUTER JOIN
                 (
                     SELECT EmploymentOATXNID,
                            EmploymentExpectedEndDate AS EEDate,
                            ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank
                     FROM EmploymentEnd
                 ) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID
                              AND enddate.destrank = 1
                      LEFT JOIN CandidatePortal CP WITH (NOLOCK) ON cp.CandidateID = cm.CandidateID
                      LEFT JOIN PortalNameMaster PNM WITH (NOLOCK) ON cp.PortalNameID = PNM.PortalNameID
                 WHERE SS.CompanyID = 1
                       AND SS.ActionID = 7
                       AND MS.ActionTaken = 7
                       AND CL.ClientID <> 110
                       AND ClientAccountTypeID = 1
                       AND HSM.HiringStatusID = 2
                      -- AND YEAR(CM.CreatedDate) > Year(DATEADD(YEAR, -3, GETDATE()))
                 --AND EmploymentProjectStatusMasterID IN (1,10,11) )	
				 
             )
                 BEGIN
                       
  SELECT ROW_NUMBER() OVER(ORDER BY Cm.CandidateID) srno,
                            Cm.CandidateID,
                            RM.RequirementID,jtm.JobTitleText,
                            Replace(Replace(Replace(Replace(Replace(Replace(Replace(Replace(Replace(Replace(Replace(Replace(Replace(Replace(Replace(Replace( 
					   Left(jtm.JobTitleText, 
					   CASE WHEN charindex('(',jtm.JobTitleText) > 1
						  then charindex('(',jtm.JobTitleText)-1
						  else Len(jtm.JobTitleText) end
					   ), 'jr.',''),'Sr.',''),'junior',''),'senior',''),'-',','),'/',','),'_',','),'$',','),' IV',''),'IV ',''),'III',''),'II',''),' V',''),'V ',''),' I',''),'I ','')
					  AS JobTitleTextNew,
					   ( cr.ResumeContent) as  ResumeContent,
                            e.PayRate,
					   cr.ResumeID,
                            --CASE WHEN > 1 then 'Y' ELSE 'N' END AS [Is job title found in resume],
					   CASE WHEN CHARINDEX(jtm.JobTitleText, cr.ResumeContent)> 1 then 'Y' ELSE 'N' END AS [Is job title found in resume],
                            CM.CreatedDate AS CreatedResume,
                            CM.ProfileUpdatedOn AS UpdatedResume,
                            ISNULL(RD.ModifiedDate, RD.CreatedDate) AS ReqCreatedDate,
                            e.EmploymentStartDate,
                            PNM.PortalNameText,
                            DATEDIFF(month, CM.CreatedDate, ISNULL(RD.ModifiedDate, RD.CreatedDate)) AS [Resume created date to requirement created date time difference in months],
                            DATEDIFF(month, CM.ProfileUpdatedOn, e.EmploymentStartDate) AS [Resume update time in months from the day of requirement hired]
					   , SubmissionDate = (SELECT  SU1.SubmissionDate 
									   FROM MultipleSelection MS1 WITH (NOLOCK) 
									   inner join SingleSelection SS1 WITH (NOLOCK) 					on ss1.SelectionID=MS1.SelectionID
									   inner join Selection S1 WITH (NOLOCK) 					on S1.SelectionID=Ms1.SelectionID
									   INNER JOIN dbo.SubmissionTXN AS ST1 WITH (NOLOCK)					ON ST1.MultipleSelectionID = MS1.MultipleSelectionID
									   INNER JOIN dbo.SubmissionMaster AS SM1 WITH (NOLOCK) 					ON SM1.SubmissionID = ST1.SubmissionID
									   LEFT JOIN dbo.SubmissionByUser AS SU1 WITH (NOLOCK) ON SU1.submissionId = SM1.SubmissionID
								   WHERE SS1.ActionID >= 3 
									   AND SM1.SubmissionStatus = 2
									   AND MS1.ActionTaken = 3
									   AND S1.CandidateID=s.CandidateID
									   and S1.RequirementID = S.RequirementID
								    )
					  ,CAD.Latitude    CLat
					  ,CAD.Longitude   Clog
					  ,RAD.Latitude    RLat
					  ,Rad.Longitude   RLog
					  ,CASE WHEN CAD.Latitude IS NOT NULL THEN 
					   GEOGRAPHY::Point(CAD.Latitude, CAD.Longitude, 4326) ELSE NULL END as geo1   
                     INTO #CandList
                     FROM Selection S WITH (NOLOCK)
                          INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
                          INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = S.CandidateID
                          INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
                          INNER JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID
                          INNER JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = RM.RequirementID
                          INNER JOIN JobTitleMaster jtm WITH (NOLOCK) ON jtm.JobTitleID = RM.JobTitleID
                          INNER JOIN ClientMaster CL WITH (NOLOCK) ON RM.ClientID = CL.ClientID
                          INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
                          INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
                          INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                          LEFT JOIN [dbo].CandidateResume CR WITH (NOLOCK) ON CR.CandidateID = CM.CandidateID
                          LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOTxn WITH (NOLOCK) ON EOTxn.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
                          INNER JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID
                          LEFT JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOTxn.EmploymentOATXNID
                          LEFT JOIN CandidateContactTxn CCTX WITH (NOLOCK) ON CCTX.CandidateID = CM.CandidateID --Change made by Nehal
                          LEFT OUTER JOIN Employment E WITH (NOLOCK) ON EOTxn.EmploymentOATXNID = E.EmploymentOATXNID
					 Left join Beta_vw_AddressDetail CAd WITH (NOLOCK) ON CCTX.AddressID = CAD.AddressID
					 Left join Beta_vw_AddressDetail RAD WITH (NOLOCK) ON RL.AddressID = RAD.AddressID
                          LEFT OUTER JOIN
                     (
                         SELECT EmploymentOATXNID,
                                EmploymentExpectedEndDate AS EEDate,
                                ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank
                         FROM EmploymentEnd
                     ) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID
                                  AND enddate.destrank = 1
                          LEFT JOIN CandidatePortal CP WITH (NOLOCK) ON cp.CandidateID = cm.CandidateID
                          LEFT JOIN PortalNameMaster PNM WITH (NOLOCK) ON cp.PortalNameID = PNM.PortalNameID
                     WHERE SS.CompanyID = 1
                           AND SS.ActionID = 7
                           AND MS.ActionTaken = 7
                           AND CL.ClientID <> 110
                           AND ClientAccountTypeID = 1
                           AND HSM.HiringStatusID = 2
                          -- AND YEAR(cr.CreatedDate) > Year(DATEADD(YEAR, -3, GETDATE()))
                
				 

				DECLARE @min int  =1, @max INT = 0;
				  Select @max = MAX(Srno) from #CandList
				  While @min<=@max
				  begin
				  DECLARE @JobTitleText varchar(100) = '', @RID INT = 0 ;
				  Select @JobTitleText = JobTitleTextNew, @RID = ResumeID from #CandList where srno = @min;
				  SET @JobTitleText = dbo.udf_ProperStringforFullTextSearch(@JobTitleText);
				   --Select @min , @JobTitleText
				  IF Exists(Select 1 from CandidateResume crr WITH(NOLOCK) Where crr.ResumeID = @RID and Contains(crr.ResumeContent, @JobTitleText))
				    begin
					   UPDATE #CandList SET [Is job title found in resume] =  'Y' WHERE srno =@min
				    end	
				    else
				    BEGIN
					   UPDATE #CandList SET [Is job title found in resume] =  'N' WHERE srno =@min
				    END 
				    

				  SET @min=@min+1
				  ENd

				 --  Select 
					--   srno,
     --                       CandidateID,
     --                       RequirementID, JobTitleText,
     --                      [Is job title found in resume]
				 --FROM #CandList ORDER BY RequirementID;
				  Select 
					   srno,
                            CandidateID,
                            RequirementID,
                            JobTitleText,JobTitleTextNew,
					   ResumeContent,
                            PayRate,
                            --CASE WHEN EXISTS(Select 1 from CandidateResume crr WITH(NOLOCK) Where crr.ResumeID = tt.ResumeID and freetext(crr.ResumeContent, tt.JobTitleText)) then 'Y' ELSE 'N' END AS 
					   [Is job title found in resume],
                            CreatedResume,
                            UpdatedResume,
                            ReqCreatedDate,
                            EmploymentStartDate,
                            PortalNameText,
					   CASE WHEN CreatedResume > ReqCreatedDate then -1 else
                            DATEDIFF(month, CreatedResume, ReqCreatedDate) + 1 END AS [Resume created date to requirement created date time difference in months],
                            DATEDIFF(month, EmploymentStartDate, UpdatedResume) AS [Resume update time in months from the day of requirement hired]
					   ,SubmissionDay =  DATEDIFF(DAY,SubmissionDate, ReqCreatedDate)
					   ,SubmissionHour =  DATEDIFF(Hour,SubmissionDate, ReqCreatedDate)
					   
					  ,CASE WHEN CLat IS NOT NULL THEN 
					   ROUND((geo1.STDistance(GEOGRAPHY::Point(ISNULL(RLat,0),ISNULL(RLog,0), 4326)))/ 1609.344, 2)  ELSE 0 END
					   AS Miles,
					   CASE WHEN CreatedResume > ReqCreatedDate THEN -1 ELSE
					    DATEDIFF(month,ReqCreatedDate , UpdatedResume)+1 END ReqDatetoResumeUpdatedDateInMonth
					  --,CLat
					  --,Clog
					  --,RLat
					  --,RLog
				 FROM #CandList
				  Order by RequirementID 

				 DROP TABLE #CandList

                 END
			  ELSE
			  BEGIN
			    SELECT null srno,
                            null CandidateID,
                            null RequirementID,
                            null JobTitleText,
                            null ResumeContent,
                            null PayRate,
                            NULL [Is job title found in resume],
                            null AS UpdatedResume,
                            null AS ReqCreatedDate,
                            null EmploymentStartDate,
                            null PortalNameText,
                            null AS [Resume created date to requirement created date time difference in months],
                            null AS [Resume update time in months from the day of requirement hired]
                     --INTO #CandList
                     
			  END;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

