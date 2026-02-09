
CREATE PROCEDURE [usp_RTN_CandidateJobsListforCRA]
-- =============================================
-- Author		: Sandip Patel.
-- Create date	: 03-12-2018 
-- Description	: Fetch records from [CandidateRequirementActivityTxn] like applied , saved and shared jobs.
-- Parameters  : EXEC [dbo].[usp_RTN_CandidateJobsListforCRA] @CandidateID = 1250823 
-- =============================================
-- Add the parameters for the stored procedure here		
--DECLARE		  

		  @CandidateID int =  0				 
              
AS
     BEGIN
         BEGIN TRY
             ---SET NOCOUNT ON added to prevent extra result sets from
             SET NOCOUNT ON;
		   DECLARE @WebUrl VARCHAR(250)= (Select [URLName] FROM [dbo].[WebsiteURL] WHERE [URLID] = 4)
 
		  
		  IF OBJECT_ID('tempdb..#OpenRequirementIDs') IS NOT NULL
                 BEGIN
                     DROP TABLE #OpenRequirementIDs;
                 END;

            CREATE TABLE #OpenRequirementIDs(RequirementID INT);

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
                          AND isnull(RD.ModifiedDate, rm.CreatedDate) > DATEADD(D, -15, GETDATE());
			 




             IF EXISTS(SELECT 1 FROM [dbo].[CandidateRequirementActivityTxn] CRA WITH(NOLOCK)
								 LEFT OUTER JOIN Selection S WITH (NOLOCK) ON S.RequirementID = CRA.RequirementID and S.CandidateID=@CandidateID  
						 LEFT OUTER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
							 WHERE CRA.CandidateID = @CandidateID AND SS.ActionID = 2
								AND EXISTS(Select 1 from #OpenRequirementIDs T Where T.RequirementID = CRA.RequirementID ))
                 BEGIN  
			  
			  SELECT RM.RequirementID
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
					   ,(Select [URLName] from [dbo].[WebsiteURL] Where [URLID] = 3) + LTRIM(STR(RM.RequirementID)) + '/' AS ShareUrl
					   ,CM.CityName AS RequirementCityName
					   ,SM.StateShortName AS RequirementState
					   ,ZCM.ZIPCode AS RequirementZipcode
					   ,S.SelectionID
					   ,PT.ProspectiveID
					   ,PV.VendorID 
					   ,CRAURL = CASE WHEN SS.ActionID = 2 THEN (CASE WHEN RM.ClientID = 15 THEN
						  REPLACE(@WebUrl,'/cra?','/commonwealthpa?' )
					    WHEN RM.ClientID = 29 THEN
						  REPLACE(@WebUrl,'/cra?','/Frontier?')
						  ELSE @WebUrl END
					    )
					    ELSE NULL END +  [dbo].[AESEncrypt](Concat('sID=', RTRIM(LTRIM(STR(S.SelectionID))) , '&pID=' , RTRIM(LTRIM(STR(PT.ProspectiveID))) , 
											CASE WHEN PV.VendorID > 0 
													THEN  CONCAT('&vID=', RTRIM(LTRIM(STR(PV.VendorID)))) ELSE '' END  ))
									

					 FROM [dbo].[CandidateRequirementActivityTxn] BSM WITH (NOLOCK)  
						 INNER JOIN RequirementMASter RM WITH (NOLOCK) ON bsm.RequirementID=rm.RequirementID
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
		  
		  				 LEFT OUTER JOIN MultipleSelection MS WITH(NOLOCK) ON Ms.SelectionID = S.SelectionID and MS.ActionTaken = SS.ActionID  
						 LEFT OUTER JOIN ProspectiveTXN PT WITH(NOLOCK) ON PT.MultipleSelectionID = MS.MultipleSelectionID
						 LEFT OUTER JOIN ProspectiveVendor PV WITH(NOLOCK) ON PT.ProspectiveID = PV.ProspectiveID

						 LEFT OUTER JOIN ActionMaster ACM WITH (NOLOCK) ON ACM.ActionID = SS.ActionID 
						 LEFT OUTER JOIN CategoryMaster CTM WITH (NOLOCK) ON CTM.CategoryID = rm.CategoryID
						 LEFT OUTER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
						 LEFT OUTER JOIN UserMaster UM WITH (NOLOCK) ON RUT.TeamLead = um.UserID	
	   			    WHERE BSM.CandidateID = @CandidateID AND EXISTS(Select 1 from #OpenRequirementIDs T Where T.RequirementID = BSM.RequirementID) 
							 AND SS.ActionID = 2
							 AND JobActivityTypeID = 1
					   ORDER BY BSM.CandidateID DESC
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

