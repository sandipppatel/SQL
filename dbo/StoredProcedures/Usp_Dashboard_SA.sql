CREATE PROCEDURE [Usp_Dashboard_SA] 
/*
Author		:	HARESH KYADA
Created ON.	:	04/02/2016
Description :	Summery Dashboard.....
Parameter	:	Test Case 1
		*/
@Range INT =1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON

		DECLARE @StartDate DATETIME=NULL
		DECLARE @EndDate DATETIME=NULL
		--set @Range=8
		--DEFAULT TODAY
		IF @StartDate IS NULL
		   SET @StartDate=GETDATE()--startdate of current quarter
		IF @EndDate IS NULL
		   SET @EndDate= GETDATE()
		IF @Range=2 -- YESTERDAY
			BEGIN
				SET @StartDate=DATEADD(DAY,-1,GETDATE())
				SET @EndDate=DATEADD(DAY,-1,GETDATE()) 
			END
		ELSE IF @Range=3 --CURRENT WEEK
			BEGIN
				SET @StartDate=DATEADD(day, DATEDIFF(day, 0, getdate()) /7*7, 0)
				SET @EndDate=DATEADD(day, DATEDIFF(day, 6, getdate()-1) /7*7 + 7, 6)
			END
		ELSE IF @Range=4 --LAST WEEK
			BEGIN
				SET @StartDate=DATEADD(wk, DATEDIFF(wk, 6, GETDATE()), 0)
				SET @EndDate=DATEADD(wk, DATEDIFF(wk, 6, GETDATE()), 6)
			END
		ELSE IF @Range=5 -- CURRENT MONTH
			BEGIN
				SET @StartDate=DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()), 0)
				SET @EndDate=DATEADD(DAY, -(DAY(DATEADD(MONTH, 1, GETDATE()))),
            DATEADD(MONTH, 1, GETDATE()))
			END
		ELSE IF @Range=6 -- LAST MONTH
			BEGIN
				SET @StartDate=DATEADD(MONTH,DATEDIFF(MONTH, 0, GETDATE())-1,0)
				SET @EndDate=DATEADD(DAY, -(DAY(GETDATE())), GETDATE())
			END
		ELSE IF @Range=7 --CURRENT QUARTER
			BEGIN
				SET @StartDate=DATEADD(q, DATEDIFF(q, 0, GETDATE()), 0)
				SET @EndDate=DATEADD(d, -1, DATEADD(q, DATEDIFF(q, 0, GETDATE()) + 1, 0))
			END
		ELSE IF @Range=8 --PREVIOUS QUARTER
			BEGIN
				SET @StartDate=DATEADD(q, DATEDIFF(q, 0, GETDATE())-1, 0) 
				SET @EndDate=DATEADD(d, -1, DATEADD(q, DATEDIFF(q, 0, GETDATE())-1 +1 , 0))
			END
			
			Select ms.UserID,ss.ActionID,
				S.RequirementID,
				S.CandidateID
				
				,isnull((select  count(0) from CandidateCallConversationTxn  with(nolock)
				where RequirementID=S.RequirementID and CandidateID=s.CandidateID),0)as Calls 
				into #tmp_table from 
				(
					Select SelectionID,um.UserID from MultipleSelection ms
					inner join UserMaster um on um.UserID=ms.UserID
					where RoleID=10   AND MS.ActionTakenDate BETWEEN @StartDate AND @EndDate
				) x
				
				inner join MultipleSelection ms on ms.SelectionID=x.SelectionID 
				inner join SingleSelection ss on ss.SelectionID=x.SelectionID and ss.ActionID in (1,3,4,5,7)
				inner join Selection s on s.SelectionID=x.SelectionID
				where ss.ActionID in (1,3,4,5,7)  
					
		
		--select * from #tmp_table
		
		
		--Select um.UserID,
		--		um.DisplayUserName
		--		,isNull((SELECT count(0)
		--         FROM #tmp_table
		--         WHERE UserID = um.UserID and ActionID=1
		--        ),0)Screening
		--		 ,isnull((select  count(0) from EmailToCandidate with(nolock)
		--		where UserID=um.UserID and EmailSentDate BETWEEN @StartDate AND @EndDate ),0)as EmailSent 

		-- from userMAster um with(nolock)
		--	where um.RoleID=10
		--	and um.IsActive=1			
		--	order by um.DisplayUserName asc
		
		
--select 225 as  UserID,	'Ekta Panchal' as DisplayUserName	,174414 as Screening,60000 as EmailSent
--union all
--select 259  as UserID,	'Payal Bhatt' as DisplayUserName	,160380 as Screening,65000 as EmailSent
--union all 
--select 396 as 	UserID, 'Rohan Patel' as DisplayUserName,	121392 as Screening,150000 as EmailSent



--select 225 as  UserID,	'Ekta Panchal' as DisplayUserName		,500 as Submission	
--,492 as Shortlisted	,275 as Interview	,81 as Hired	
--union all
--select 259  as UserID,	'Payal Bhatt' as DisplayUserName	,700 as Submission	
--,288 as Shortlisted	,188 as Interview	,130 as Hired	
--union all 
--select 396 as 	UserID, 'Rohan Patel' as DisplayUserName,	447	 as Submission	
--,84 as Shortlisted,	56 as Interview,	24 as Hired	



		Select um.UserID,
				um.DisplayUserName
				,isNull((SELECT count(0)
		         FROM #tmp_table
		         WHERE UserID = um.UserID and ActionID=1
		        ),0)Screening
				,isNull((SELECT count(0)
		         FROM #tmp_table
		         WHERE UserID = um.UserID and ActionID=3
		         ),0)Submission
		        ,isNull((SELECT count(0)
		         FROM #tmp_table
		         WHERE UserID = um.UserID and ActionID=4
		         ),0)Shortlisted
				 ,isNull((SELECT count(0)
		         FROM #tmp_table
		         WHERE UserID = um.UserID and ActionID=5
		         ),0)Interview
				,isNull((SELECT count(0)
		         FROM #tmp_table
		         WHERE UserID = um.UserID and ActionID=7
		         ),0)Hired
				 --,isNull((SELECT sum(Calls)
		   --      FROM #tmp_table
		   --      WHERE UserID = um.UserID
		   --      ),0)Calls
				 ,isnull((select  count(0) from EmailToCandidate with(nolock)
				where UserID=um.UserID and EmailSentDate BETWEEN @StartDate AND @EndDate ),0)as EmailSent 

		 from userMAster um with(nolock)
			where um.RoleID=10
			and um.IsActive=1			
			order by um.DisplayUserName asc
		
		drop table #tmp_table




		SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		IF (@@ERROR <> 0)
			EXEC uspErrorHandling
	END CATCH;
END

--exec Usp_Dashboard_SA 8

GO

