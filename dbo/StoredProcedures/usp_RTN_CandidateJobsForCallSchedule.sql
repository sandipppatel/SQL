

CREATE PROCEDURE [dbo].[usp_RTN_CandidateJobsForCallSchedule]
-- =============================================
-- Author		: Sandip Patel.
-- Create date	: 20 Aug 2021
-- Description	: Fecth Requirement records for make call schedule.
-- Parameters  : EXEC [dbo].[usp_RTN_CandidateJobsForCallSchedule] @CandidateID = 1241107, @JobActivityTypeID = 2
-- =============================================
-- Add the parameters for the stored procedure here		
--DECLARE		  

		  @CandidateID int =  0				 
          ,@JobActivityTypeID int = 6
		  ,@PageNo INT = 1
		  ,@PageSize INT = 10
AS
     BEGIN
         BEGIN TRY
             ---SET NOCOUNT ON added to prevent extra result sets from
             SET NOCOUNT ON;
		   	
			DECLARE @FirstRec INT
			SELECT @FirstRec = (@PageNo - 1) * @PageSize
		  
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
                    ---WHERE StatusID = 1

                    UNION ALL
                    
				SELECT RST.RequirementID ---, RD.ModifiedDate, rm.CreatedDate
                    FROM RequirementStatusTxn RST WITH (NOLOCK)
                         INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID
                         INNER JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID
                    WHERE StatusID = 6
                          AND isnull(RD.ModifiedDate, rm.CreatedDate) > DATEADD(D, -15, GETDATE());
			 




             --IF EXISTS(SELECT 1 FROM [dbo].[CandidateRequirementActivityTxn] WHERE CandidateID = @CandidateID AND JobActivityTypeID = @JobActivityTypeID)
             --    BEGIN  
			 
			  SELECT   RM.RequirementID
					 ,RM.RequirementCode
					 ,coalesce(CM.CityName+', ', '')+ coalesce(SM.StateShortName + ' ', '') + isnull(ZCM.ZIPCode, '') AS RequirementAddress
					 ,JT.JobTitleText
					 ,RD.CreatedDate
					 ,RM.RequirementOpenDate
					 ,LTRIM(RTRIM(REPLACE(RM.RequirementDuration,'Perm','Permanent'))) as RequirementDuration
					 ,RR.BillRateFromClient 
					 ,RR.PayRateToCandidate
					 ,RM.RequirementCloseTentativeDate
					 ,RM.RequirementJobDescription
					 ,REPLACE(REPLACE(REPLACE(REPLACE([dbo].[udf_StripHTML](RM.RequirementJobDescription),'&amp;',''),'&nbsp;',''),'\r\n',''),'&rsquo;','''')  AS RequirementJobDescriptionText
					 ,S.SelectionID
					 ,COUNT(RM.RequirementID) Over() as TotalCount
					 ,ZCM.Latitude
					 ,ZCM.Longitude
					 ,IsApplyThroughRTN = (CASE WHEN EXISTS (Select 1 from CandidateRequirementActivityTxn CRA WITH(NOLOCK) Where CRA.Requirementid = RM.RequirementID and Candidateid = @CandidateID and JobActivityTypeID = 1) THEN 1 ELSE 0 END)
					 ,IsSavedThroughRTN = (CASE WHEN EXISTS (Select 1 from CandidateRequirementActivityTxn CRA WITH(NOLOCK) Where CRA.Requirementid = RM.RequirementID and Candidateid = @CandidateID and JobActivityTypeID = 2) THEN 1 ELSE 0 END)
					 ,IsSharedThroughRTN = (CASE WHEN EXISTS (Select 1 from CandidateRequirementActivityTxn CRA WITH(NOLOCK) Where CRA.Requirementid = RM.RequirementID and Candidateid = @CandidateID and JobActivityTypeID = 3) THEN 1 ELSE 0 END)
					 ,IsViewedThroughRTN = (CASE WHEN EXISTS (Select 1 from CandidateRequirementActivityTxn CRA WITH(NOLOCK) Where CRA.Requirementid = RM.RequirementID and Candidateid = @CandidateID and JobActivityTypeID = 4) THEN 1 ELSE 0 END)
					 , CASE WHEN ACM.ActionID = 1 THEN 'Application Received'
							 WHEN ACM.ActionID = 2 THEN 'In Review'
							 WHEN ACM.ActionID = 3 THEN 'Submitted'
							 WHEN ACM.ActionID = 4 THEN 'Shortlisted'
							 WHEN ACM.ActionID = 5 THEN 'Interviewed'
							 WHEN ACM.ActionID = 6 THEN 'Offer Received' 
							 WHEN ACM.ActionID = 7 THEN 'Hired' 
								--CASE WHEN OAM.HiringStatusID = 1  THEN 'On Boarding'
								--  WHEN OAM.HiringStatusID = 2  THEN 'Hired' 
								--  WHEN OAM.HiringStatusID = 3  THEN 'Not Hired' 
								--  END
						  ELSE ''
							END	AS StatusName
					 ,CTM.CategoryName
					 ,(CASE WHEN DATEDIFF(MM,RM.CreatedDate,GETDATE()) > 12 THEN CONVERT(VARCHAR(20), RM.CreatedDate, 107) 
					    WHEN DATEDIFF(MM,RM.CreatedDate,GETDATE()) > 8 THEN '8 Months ago'
					    WHEN DATEDIFF(MM,RM.CreatedDate,GETDATE()) > 6 THEN '6 Months ago'
					    WHEN DATEDIFF(MM,RM.CreatedDate,GETDATE()) > 4 THEN '4 Months ago'
					    WHEN DATEDIFF(MM,RM.CreatedDate,GETDATE()) > 2 THEN '2 Months ago'
					    WHEN DATEDIFF(MM,RM.CreatedDate,GETDATE()) > 1 THEN '1 Month ago'
					    WHEN DATEDIFF(DD,RM.CreatedDate,GETDATE()) > 15 THEN '15 Days ago'
					    WHEN DATEDIFF(DD,RM.CreatedDate,GETDATE()) > 7 THEN '7 Days ago'
					    WHEN DATEDIFF(DD,RM.CreatedDate,GETDATE()) > 1 THEN '1 Day ago'
					    WHEN DATEDIFF(DD,RM.CreatedDate,GETDATE()) <= 1 THEN 'Today'
					  END 	 )  AS JobPostDuration
					  ,UM.DisplayUserName
					  ,UM.UserEmail
					   ,CASE WHEN ISNULL(UM.CellPhone, UM.WorkPhone) is null then '908-704-8843 ✖ '+ LTRIM(STR(UM.Extension))
						  ELSE ISNULL(UM.CellPhone, UM.WorkPhone) END  Mobile
					   --,(Select [URLName] from [dbo].[WebsiteURL] Where [URLID] = 3) + LTRIM(STR(RM.RequirementID)) + '/' AS ShareUrl
					   ,(Select [URLName] from [dbo].[WebsiteURL] Where [URLID] = 3) + LTRIM(STR(RM.RequirementID)) AS ShareUrl
					   ,CM.CityName AS RequirementCityName
					   ,SM.StateShortName AS RequirementState
					   ,ZCM.ZIPCode AS RequirementZipcode
					   ,RSD.StatusID
					   ,RSD.StatusName as [Status]
					   ,CASE WHEN @JobActivityTypeID = 6 THEN 1 ELSE 0 END as isMarketingMailSent 
					   INTO #AA
					 FROM  RequirementMASter RM WITH (NOLOCK)  
						 LEFT JOIN [dbo].[CandidateRequirementActivityTxn] BSM WITH (NOLOCK)   ON bsm.RequirementID=rm.RequirementID
						 LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID
						 LEFT OUTER JOIN AddressMASter AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID
						 LEFT OUTER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID
						 LEFT OUTER JOIN CityMASter CM WITH (NOLOCK) ON ZCM.CityID = CM.CityID
						 LEFT OUTER JOIN StateMASter SM WITH (NOLOCK) ON CM.StateID = SM.StateID
						 LEFT OUTER JOIN JobTitleMASter JT WITH (NOLOCK) ON RM.JobTitleID = JT.JobTitleID 
						 LEFT OUTER JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID      
						 LEFT OUTER JOIN RequirementRate RR WITH (NOLOCK) ON RR.RequirementID = RM.RequirementID      

						 LEFT OUTER JOIN Selection S WITH (NOLOCK) ON S.RequirementID = RM.RequirementID and S.CandidateID=@CandidateID  
						 LEFT OUTER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
		  
		  				 LEFT OUTER JOIN MultipleSelection MS WITH(NOLOCK) ON Ms.SelectionID = S.SelectionID and MS.ActionTaken = SS.ActionID and MS.ActionTaken = 7
						 LEFT OUTER JOIN OfferAcceptedTXN OAT  WITH(NOLOCK) ON OAT.MultipleSelectionID = Ms.MultipleSelectionID
						 LEFT OUTER JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID

						 LEFT OUTER JOIN ActionMaster ACM WITH (NOLOCK) ON ACM.ActionID = SS.ActionID 
						 LEFT OUTER JOIN CategoryMaster CTM WITH (NOLOCK) ON CTM.CategoryID = rm.CategoryID
						 LEFT OUTER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
						 LEFT OUTER JOIN UserMaster UM WITH (NOLOCK) ON RUT.TeamLead = um.UserID	
						 LEFT JOIN vw_RequirementStatusDetail RSD WITH (NOLOCK) ON RM.RequirementID = RSD.RequirementID
	   			    WHERE s.CandidateID = @CandidateID  
					   	  AND (@JobActivityTypeID  = 6 AND EXISTS(
									Select 1 from EmailToCandidate EC With(Nolock) 
									INNER JOIN EmailToCandidateTxn S1 With(Nolock) ON S1.EmailToCandidateID = EC.EmailToCandidateID
									where S1.CandidateID = @CandidateID and ec.RequirementID = RM.RequirementID  ))
					   
					 

			IF EXISTS(Select 1 from #AA)
				BEGIN
					  Select DISTINCT * from #AA  
					   ORDER BY RequirementID DESC
					   	
						OFFSET @FirstRec Rows
						 FETCH NEXT @pageSize rows ONLY
						 OPTION (RECOMPILE);

                 END
			  ELSE
			  BEGIN
				   SELECT * FROM dbo.UDF_GetSPStatusAndMessage(0,138)
				   RETURN
			  END;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
			 SELECT * FROM dbo.UDF_GetSPStatusAndMessage(0,215)
         END CATCH;
     END;

GO

