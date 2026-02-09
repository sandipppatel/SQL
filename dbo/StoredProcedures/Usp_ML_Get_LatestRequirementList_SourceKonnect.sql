CREATE PROCEDURE [Usp_ML_Get_LatestRequirementList_SourceKonnect]
-- =============================================
-- Author: Sandip Patel
-- Create date: 09/26/2019
-- Description: Get latest Requirement, that is created withing 2 mins.
-- EXEC Usp_ML_Get_LatestRequirementList
/*
Client List
242 = Celgene Biotechnology company
225 = Gilead Sciences
106 = PFIZER --- Telon
227 = Pfizer (RCI) --- RCI 
249 = FACEBOOK
86 = NIKE
162 = Pitney Bowes
216 = Amerisource Bergen
115 = SANOFI
248 = BASF Chemicals company
23 = Exelon
255	= Procter & Gamble
39 = Johnson & Johnson
---218	= JNJ SOW
257	= Johnson Controls
--236	= JNJ
153	= Bristol-Myers Squibb
278	= Quest GRI
and RM.ClientID in (242 , 225 ,106 ,227 ,249 ,86 , 162 ,216 ,115 ,248 ,23, 255, 39, 257, 153, 278)
*/
-- =============================================
@dt DATETIME = NULl
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
		   IF @dt is null 
		   BEGIN
			 RETURN ;
		   END
             --DECLARE @dt DATETIME=
             --(
             --    SELECT Dtime
             --    FROM GetLatestRequirementAtDatetime WITH (NOLOCK) WHERE ID = 1
             --);
		   DECLARE @ActiveFiledPos Int  = 0, 
			 @StartDate DATETIME  = DATEADD(wk, DATEDIFF(wk,0,GETDATE()), 0),
			 @EndDate DATETIME  = DATEADD(wk, DATEDIFF(wk,0,GETDATE()), 5)
           
 		 --SELECT S.RequirementID,  count(0) as ActiveFiledPos INTO #ActiveFiledPos FROM Selection S WITH(NOLOCK)
				--	INNER JOIN MultipleSelection MS WITH(NOLOCK)
				--		ON MS.SelectionID=S.SelectionID
				--	INNER JOIN OfferAcceptedTXN OTXN WITH(NOLOCK)
				--		ON OTXN.MultipleSelectionID=MS.MultipleSelectionID
				--	INNER JOIN EmploymentOfferAcceptedTXN EOTXN WITH(NOLOCK)
				--		ON EOTXN.OfferAcceptedTXNID=OTXN.OfferAcceptedTXNID
				--	INNER JOIN Employment E ON E.EmploymentOATXNID=EOTXN.EmploymentOATXNID
				--	INNER JOIN RequirementMaster RM WITH (NOLOCK)
				--		ON RM.RequirementID=S.RequirementID
				--WHERE  RM.RequirementID IN(
				--	select s.RequirementID from Selection S WITH(NOLOCK)
				--	INNER JOIN MultipleSelection MS WITH(NOLOCK)
				--		ON MS.SelectionID=S.SelectionID
				--	where MS.ActionTakenDate BETWEEN   @StartDate AND @EndDate
				--)
				--Group by S.RequirementID


     --                UPDATE [dbo].[GetLatestRequirementAtDatetime]
     --                  SET
     --                      DTIME = GETDATE()
				 --where ID = 1;
                     
				 --WAITFOR DELAY '00:00:05';
				 -- for new Jobs
				Select RequirementID, CreatedDate Into #Tmp 
				 from (

                   SELECT RequirementID , RM.CreatedDate
                     FROM RequirementMaster RM WITH (NOLOCK)
                     WHERE RM.CreatedDate >= @dt
						AND NOT EXISTS (Select 1 from SourceAbled.DBO.ResumeMatch R WITH(NOLOCK) 
								WHERE R.Source = 'R' AND R.RequirementSourceID = 2 AND RM.RequirementID = R.RequirementID )
						AND NOT EXISTS(Select 1 from JobTitleMaster JTM WITH(NOLOCK) Where JTM.JobtitleID = 16309 and  JTM.JobtitleID= RM.JobtitleID)   
						AND Exists (select 1 from RequirementStatusTxn rst with(nolock) where rst.StatusID in (1,6,10,11) AND rst.RequirementID = rm.RequirementID)
						--AND RM.ClientID in (39,153)

				    --UNION 
				--SELECT RequirementID
				--FROM RequirementMaster RM WITH (NOLOCK)
				--WHERE RM.ModifiedDate IS NOT NULL and DATEDIFF(MINUTE, RM.CreatedDate , RM.ModifiedDate) > 240 
				--AND EXISTS (Select 1 from SourceAbled.DBO.ResumeMatch R WITH(NOLOCK) 
								--WHERE R.Source = 'R' AND R.RequirementSourceID = 2 AND RM.RequirementID = R.RequirementID
				--				    group by R.RequirementID having count(1) = 1 )
				--AND RM.ModifiedDate >= @dt ;   
				
				
				-- Past Jobs Updated   
				--SELECT RequirementID, RM.ModifiedDate as CreatedDate
				--FROM RequirementMaster RM WITH (NOLOCK)
				--WHERE RM.ModifiedDate IS NOT NULL --AND DATEDIFF(MINUTE, RM.CreatedDate , RM.ModifiedDate) <= 240 
				--AND NOT EXISTS (Select 1 from SourceAbled.DBO.ResumeMatch R WITH(NOLOCK) 
								--WHERE R.Source = 'R' AND R.RequirementSourceID = 2 AND RM.RequirementID = R.RequirementID
				--				    group by R.RequirementID having count(1) >= 1 )
				--AND RM.ModifiedDate >= @dt
				--AND Exists
				--(select 1 from RequirementStatusTxn rst with(nolock) where rst.StatusID in (1,6,10,11) AND rst.RequirementID = rm.RequirementID)



				 --SELECT Distinct RM.RequirementID, ISNULL(RM.ModifiedDate, RM.CreatedDate) CreatedDate --,rm.PositionsOpened,
				 --   -- (rm.PositionsOpened  - ISNULL((Select T.ActiveFiledPos from #ActiveFiledPos T Where T.RequirementID = Rm.RequirementID),0))
       
					--			    FROM RequirementMaster RM WITH (NOLOCK)
					--				   Inner join RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID
					--			    WHERE RM.CompanyID=1
					--			    AND RM.RequirementID IN(
					--				    select s.RequirementID from Selection S WITH(NOLOCK)
					--				    INNER JOIN MultipleSelection MS WITH(NOLOCK)
					--					    ON MS.SelectionID=S.SelectionID
					--				    where MS.ActionTakenDate BETWEEN   @StartDate AND @EndDate
					--			    )
					--			    AND 
					--				(rm.PositionsOpened  - ISNULL((Select T.ActiveFiledPos from #ActiveFiledPos T Where T.RequirementID = Rm.RequirementID),0)) >= 1
					--			    AND CAST(RM.CreatedDate as DATE) <> CAST(GETDATE() AS DATE)
					--			    AND RST.StatusID in (1,11)
					--			    AND Not EXISTS (Select 1 from SourceAbled.DBO.ResumeMatch R WITH(NOLOCK) 
								--WHERE R.Source = 'R' AND R.RequirementSourceID = 2 AND WHERE RM.RequirementID = R.RequirementID )
					--			    AND NOT EXISTS(Select 1 from JobTitleMaster JTM WITH(NOLOCK) Where JTM.JobtitleID = 16309 and  JTM.JobtitleID= RM.JobtitleID)   

				     
			 --   UNION 
				---- Same day updated jobs after 4 hours 
				--SELECT RequirementID , @dt as CreatedDate
				--FROM RequirementMaster RM WITH (NOLOCK)
				--WHERE RM.ModifiedDate IS NOT NULL --AND DATEDIFF(MINUTE, RM.ModifiedDate, @dt ) > 240 
				--AND EXISTS (Select 1 from SourceAbled.DBO.ResumeMatch R WITH(NOLOCK) 
								--WHERE R.Source = 'R' AND R.RequirementSourceID = 2 AND RM.RequirementID = R.RequirementID
				--AND NOT EXISTS(Select 1 from JobTitleMaster JTM WITH(NOLOCK) Where JTM.JobtitleID = 16309 and  JTM.JobtitleID= RM.JobtitleID)   
				--AND DATEDIFF(MINUTE, R.CreatedDate, @dt ) > 120
				--				    group by R.RequirementID having count(1) = 1 )
				--AND  CAST(RM.CREATEDDATE as DATE) = CAST( GETDATE() AS DATE)
				--AND Exists (select 1 from RequirementStatusTxn rst with(nolock) where rst.StatusID in (1,10,11) AND rst.RequirementID = rm.RequirementID)

)X

		  IF EXISTS
             (
                 SELECT RequirementID
                 FROM #Tmp
             )
                 BEGIN

			 
			 
				SELECT   ROW_NUMBER() OVER(Partition By RequirementID Order by CreatedDate desc) Srno, RequirementID, CreatedDate INTO #Top5Req
				    From #Tmp 
				    Where 
					--Exists (SELECT 1  FROM RequirementUserTxn RM WITH (NOLOCK)
						  --WHERE RM.RequirementID = #tmp.RequirementID
						  --AND (IsTLApproved =1 )
						  --)
						  --AND Exists (Select 1 from RequirementMaster RM With(NOLOCK) Where Rm.RequirementID = #tmp.RequirementID and RM.ClientID <> 110)
						  --AND Exists (Select 1 from RequirementMaster RM With(NOLOCK) Where Rm.RequirementID = #tmp.RequirementID and RM.ClientID in (242 , 225 ,106 ,227 ,249 ,86 , 162 ,216 ,115 ,248 ,23, 255, 39, 257, 153, 278))
						  

						  --AND 
						  RequirementID <> 40074
					    ORDER BY CreatedDate asc  

 
			  --Select  *  from #Top5Req  ORDER BY CreatedDate asc  

			  DECLARE @CreatedDate Datetime  = null;
			  Select top 6 @CreatedDate = CreatedDate from #Top5Req Where Srno = 1 ORDER BY CreatedDate asc  

			  Select top 5 RequirementID, @CreatedDate AS DT
						  from #Top5Req Where Srno = 1 ORDER BY CreatedDate asc  


			 --;WITH AD AS(
				--Select ROW_NUMBER() OVER(Partition By RequirementID Order by CreatedDate asc) Srno, RequirementID
				--    From #Tmp 
				--    Where Exists (SELECT 1  FROM RequirementUserTxn RM WITH (NOLOCK)
				--		  WHERE RM.RequirementID = #tmp.RequirementID
				--		  AND (IsTLApproved =1 )
				--		  )
				--		  AND Exists (Select 1 from RequirementMaster RM With(NOLOCK) Where Rm.RequirementID = #tmp.RequirementID and RM.ClientID <> 110)
				--    )
			 --Select top 5 RequirementID from AD Where AD.Srno = 1

			 -- ;WITH ADt AS(
				--Select ROW_NUMBER() OVER(Partition By RequirementID Order by CreatedDate asc) Srno, CreatedDate
				--    From #Tmp 
				--    Where Exists (SELECT 1  FROM RequirementUserTxn RM WITH (NOLOCK)
				--		  WHERE RM.RequirementID = #tmp.RequirementID
				--		  AND (IsTLApproved =1 )
				--		  )
				--		    AND Exists (Select 1 from RequirementMaster RM With(NOLOCK) Where Rm.RequirementID = #tmp.RequirementID and RM.ClientID <> 110)
				--    )
			 --Select top 6 @CreatedDate = CreatedDate from ADt Where ADt.Srno = 1

				---- Commented by Sandip patel on 12Jan2021  as per Eamil on 'Sourcepros Database error log'
				    /*				Hi Sandip Bhai,

				    As suggested, please comment Begin Transaction and Commit Transaction FOR A WEEK to check the difference in results.

				    Please confirm once done.
				    */
				    --BEGIN TRY
					   --BEGIN TRANSACTION;
						  --UPDATE [dbo].[GetLatestRequirementAtDatetime]
						  --  SET
							 --  DTIME = --ISNULL(@CreatedDate, GETDATE())
							 --  CASE WHEN @DT >= ISNULL(@CreatedDate, @DT)  then @DT ELSE 
								--@CreatedDate END 
						  --WHERE ID = 1;
					   --COMMIT TRANSACTION;
				    --END TRY
				    --BEGIN CATCH
					   --IF @@TRANCOUNT >= 1
						  --BEGIN
							 --ROLLBACK TRANSACTION;
						  --END;
				    --END CATCH;

				  DROP TABLE #Top5Req
				  DROP TABLE #Tmp
				  --DROP TABLE #ActiveFiledPos
                 END;
             ELSE
                 BEGIN
                     SELECT TOP 0 NULL AS RequirementID;
                     RETURN;
                 END;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
             SELECT 0 AS RequirementID;
         END CATCH;
     END;

GO

