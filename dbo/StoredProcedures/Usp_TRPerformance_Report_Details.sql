


CREATE PROCEDURE [Usp_TRPerformance_Report_Details]
/*
	Author	 : Sandip Patel 
	Created On : 09-06-2017
	Decription : To fetch summary of TR Performance
	Parameters : Exec Usp_TRPerformance_Report_Details 1168, '2017-06-05 00:00:00', '2017-06-10 00:00:00'
*/
  	    @UserID int = 0,
	    @StartDate datetime= NULL, ---- '2017-06-12',
	    @EndDate datetime= NULL, ---- '2017-06-12',
	    @IsActive bit = NULL,
		@IsExport int = 0
AS
BEGIN
	BEGIN TRY

	 IF @StartDate IS NULL
		BEGIN
		   SET @StartDate=DATEADD(q, DATEDIFF(q, 0, GETDATE()), 0)--startdate of current quarter
		END
	 IF @EndDate IS NULL
		BEGIN
		   SET @EndDate= DATEADD (dd, -1, DATEADD(qq, DATEDIFF(qq, 0, GETDATE()) +1, 0))--enddate of current quarter
		END
	ELSE
		BEGIN
			SET @EndDate=  DATEADD(DD,1,@EndDate);
		END		
	  --IF @IsActive IS NULL
		 -- BEGIN
			--SELECT @IsActive = IsActive FROM UserMaster  WHERE UserID = @UserID
		 -- END

	  DECLARE @USERtbl TABLE (USERIDS INT)

	  --INSERT INTO @USERtbl
			-- Select @UserID
IF @IsExport = 1
	BEGIN
	  IF EXISTS(SELECT 1 FROM UserMaster WITH(NOLOCK) WHERE RoleID = 14 AND UserID = @UserID )
		  BEGIN
			 INSERT INTO @USERtbl
			 Select @UserID
				    UNION 
				SELECT URA.USERID 
				    FROM UserMaster U WITH(NOLOCK) INNER JOIN 
					   UserReportAuthority URA WITH(NOLOCK) ON U.USERID = URA.UserID
					   INNER JOIN UserMaster UM WITH(NOLOCK) ON URA.ParentUserID = UM.UserID 
					   WHERE UM.RoleID = 14 AND UM.UserID = @UserID   AND ((@IsActive = 1 AND U.IsActive = 1) OR (@IsActive = 0 AND 1 = 1)) 
		  END 
	   ELSE IF EXISTS(SELECT 1 FROM UserMaster WITH(NOLOCK) WHERE RoleID = 8 AND UserID = @UserID )
		  BEGIN
			 INSERT INTO @USERtbl (USERIDS) 
				VALUES(@UserID)
		  END
	  IF @UserID = 0 OR @UserID IS NULL
		  BEGIN
			 INSERT INTO @USERtbl (USERIDS) 
				SELECT UserID FROM UserMaster WHERE RoleID IN (8,14) AND ((@IsActive = 1 AND IsActive = 1) OR (@IsActive = 0 AND 1 = 1))
				--SELECT UserID FROM UserMaster WHERE RoleID IN (8) AND ((@IsActive = 1 AND IsActive = 1) OR (@IsActive = 0 AND 1 = 1))
		  END 
	END
 ELSE
	BEGIN
		INSERT INTO @USERtbl
			 Select @UserID
	END
	   --select * from @USERtbl

			 SELECT CandidateID,
						 Candidate,
						 RequirementID,
						 RequirementCode,
						 Client,
						 JobTitle,
    						  [Action],
						  ActionTakenDate  AS TransactionDate,
						  TRWorkDate,
						  UserID,
						  TRName,
						  TLName
						 , ActionTaken from (
			  SELECT S.CandidateID,
						 ISNULL(NULLIF(CONCAT(CM.FirstName, ' ', NULLIF(CONCAT(CM.LastName, ' '), ' ')), ''), cm.EMAIL) AS Candidate,
						 S.RequirementID,
						 RM.RequirementCode,
						 CLM.ClientName AS Client,
						 JTM.JobTitleText AS JobTitle,
    						 am.ActionName AS [Action],
						 ms.ActionTakenDate,
						 mS.CreationDate AS TRWorkDate,
						 ms.UserID,
						 u.DisplayUserName AS TRName,
						 --ISNULL(TLUM.DisplayUserName,'--') AS TLName
							CASE WHEN U.RoleID = 14 THEN ISNULL(u.DisplayUserName,'--') ELSE ISNULL(TLUM.DisplayUserName,'--') END AS TLName
						 ,ms.ActionTaken
				    FROM MultipleSelection AS ms WITH (NOLOCK)
					    INNER JOIN SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
					    INNER JOIN Selection AS S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
					    INNER JOIN CandidateMaster AS cm WITH (NOLOCK) ON cm.CandidateID = s.CandidateID
					    INNER JOIN RequirementMaster AS rm WITH (NOLOCK) ON rm.RequirementID = s.RequirementID
					    INNER JOIN ClientMaster AS clm WITH (NOLOCK) ON rm.ClientID = clm.ClientID
					    LEFT OUTER JOIN JobTitleMaster AS jtm WITH (NOLOCK) ON rm.JobTitleID = jtm.JobTitleID
					    INNER JOIN ActionMaster AS am WITH (NOLOCK) ON am.ActionID = ms.ActionTaken
					    INNER JOIN UserMaster AS u WITH (NOLOCK) ON MS.UserID = u.UserID
					    LEFT JOIN UserReportAuthority AS URA WITH (NOLOCK) ON URA.UserID = ms.UserID
					    LEFT JOIN UserMaster AS TLUM WITH (NOLOCK) ON TLUM.UserID = URA.ParentUserID
					    LEFT JOIN SubmissionTXN AS SUBT WITH (NOLOCK) ON SUBT.MultipleSelectionID = MS.MultipleSelectionID
					    LEFT JOIN SubmissionMaster AS SUBM WITH (NOLOCK) ON SUBT.SubmissionID = SUBM.SubmissionID

			  
				    WHERE MS.ActionTaken = 3
						AND SUBM.SubmissionStatus = 2
						AND MS.ActionTakenDate BETWEEN @StartDate AND @EndDate
						AND MS.UserID in (Select * from @USERtbl)
						AND S.CandidateID NOT IN (SELECT CandidateID From CandidatePortal WITH (NOLOCK) Where PortalNameID = 18)


			 UNION 
 
			  SELECT S.CandidateID,
							ISNULL(NULLIF(CONCAT(CM.FirstName, ' ', NULLIF(CONCAT(CM.LastName, ' '), ' ')), ''), cm.EMAIL) AS Candidate,
							S.RequirementID,
							RM.RequirementCode,
							CLM.ClientName AS Client,
							JTM.JobTitleText AS JobTitle,
    							CASE WHEN OAM.HiringStatusID = 3 THEN 'Backouts' ELSE am.ActionName END AS [Action],
    							CASE WHEN OAM.HiringStatusID = 3 THEN ISNULL(oam.ModifiedDate,oam.CreatedDate) 
								WHEN OAM.HiringStatusID = 2 THEN isnull(E.EmploymentStartDate, oam.OfferAcceptedStartDate) END AS ActionTakenDate,
							HIR.CreationDate AS TRWorkDate,
							U.UserID,
							U.DisplayUserName AS TRName,
							--ISNULL(TLUM.DisplayUserName,'--') AS TLName
							CASE WHEN U.RoleID = 14 THEN ISNULL(u.DisplayUserName,'--') ELSE ISNULL(TLUM.DisplayUserName,'--') END AS TLName
							,ms.ActionTaken
					   FROM MultipleSelection AS ms WITH (NOLOCK)
						   INNER JOIN SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
						   INNER JOIN Selection AS S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
						   INNER JOIN CandidateMaster AS cm WITH (NOLOCK) ON cm.CandidateID = s.CandidateID
						   INNER JOIN RequirementMaster AS rm WITH (NOLOCK) ON rm.RequirementID = s.RequirementID
						   INNER JOIN ClientMaster AS clm WITH (NOLOCK) ON rm.ClientID = clm.ClientID
						   LEFT OUTER JOIN JobTitleMaster AS jtm WITH (NOLOCK) ON rm.JobTitleID = jtm.JobTitleID
						   INNER JOIN ActionMaster AS am WITH (NOLOCK) ON am.ActionID = ms.ActionTaken
						   LEFT JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
						   LEFT JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
						   LEFT OUTER JOIN EmploymentOfferAcceptedTXN AS EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
						   LEFT OUTER JOIN EmploymentProjectStatusDetail AS EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
						   LEFT OUTER JOIN Employment AS E WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
						   INNER JOIN 
						   (
								SELECT SelectionID, MS.UserID, CreationDate FROM MultipleSelection MS WITH(NOLOCK) 
								 WHERE MS.ActionTaken = 3
						   )HIR ON HIR.SelectionID = MS.SelectionID
						    INNER JOIN UserMaster AS U WITH (NOLOCK) ON HIR.UserID = u.UserID
						    LEFT JOIN UserReportAuthority AS URA WITH (NOLOCK) ON URA.UserID = u.UserID
						   LEFT JOIN UserMaster AS TLUM WITH (NOLOCK) ON TLUM.UserID = URA.ParentUserID
					   WHERE  ( 
								(
								    MS.ActionTaken = 7
								    AND OAM.HiringStatusID = 3
									 AND SS.ActionID = 7
									   AND ( CAST( ISNULL(oam.ModifiedDate,oam.CreatedDate)  AS DATE) 
										  BETWEEN  CAST(ISNULL(@StartDate, ISNULL(oam.ModifiedDate,oam.CreatedDate)  ) AS DATE)
											AND CAST(ISNULL(@EndDate, ISNULL(oam.ModifiedDate,oam.CreatedDate)  ) AS DATE))	
								)
								OR
								(
								    MS.ActionTaken = 7
								    AND OAM.HiringStatusID = 2
								    AND CAST(isnull(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) 
										  BETWEEN CAST(ISNULL(@StartDate, isnull(E.EmploymentStartDate, oam.OfferAcceptedStartDate)) AS DATE)
										   AND CAST(ISNULL(@EndDate, isnull(E.EmploymentStartDate, oam.OfferAcceptedStartDate)) AS DATE)
								   AND SS.ActionID = 7
								)
							   )
						   AND MS.ActionTaken = 7
						   AND HIR.UserID in (Select * from @USERtbl)
						   AND S.CandidateID NOT IN (SELECT CandidateID From CandidatePortal WITH (NOLOCK) Where PortalNameID = 18)

			 UNION 

			  SELECT S.CandidateID,
							ISNULL(NULLIF(CONCAT(CM.FirstName, ' ', NULLIF(CONCAT(CM.LastName, ' '), ' ')), ''), cm.EMAIL) AS Candidate,
							S.RequirementID,
							RM.RequirementCode,
							CLM.ClientName AS Client,
							JTM.JobTitleText AS JobTitle,
    							'Shortlisted' AS [Action],
							Short.ActionTakenDate,
							mS.CreationDate AS TRWorkDate,
							ms.UserID,
							u.DisplayUserName AS TRName,
							--ISNULL(TLUM.DisplayUserName,'--') AS TLName
							CASE WHEN U.RoleID = 14 THEN ISNULL(u.DisplayUserName,'--') ELSE ISNULL(TLUM.DisplayUserName,'--') END AS TLName
							,4 ActionTaken
					   FROM MultipleSelection AS ms WITH (NOLOCK)
						   INNER JOIN SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
						   INNER JOIN Selection AS S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
						   INNER JOIN CandidateMaster AS cm WITH (NOLOCK) ON cm.CandidateID = s.CandidateID
						   INNER JOIN RequirementMaster AS rm WITH (NOLOCK) ON rm.RequirementID = s.RequirementID
						   INNER JOIN ClientMaster AS clm WITH (NOLOCK) ON rm.ClientID = clm.ClientID
						   LEFT OUTER JOIN JobTitleMaster AS jtm WITH (NOLOCK) ON rm.JobTitleID = jtm.JobTitleID
						   INNER JOIN ActionMaster AS am WITH (NOLOCK) ON am.ActionID = ms.ActionTaken
						   INNER JOIN UserMaster AS u WITH (NOLOCK) ON MS.UserID = u.UserID
						   LEFT JOIN UserReportAuthority AS URA WITH (NOLOCK) ON URA.UserID = ms.UserID
						   LEFT JOIN UserMaster AS TLUM WITH (NOLOCK) ON TLUM.UserID = URA.ParentUserID
						   INNER JOIN 
						   (
							 SELECT SelectionID, MS.ActionTaken, ActionTakenDate FROM MultipleSelection MS WITH(NOLOCK) 
								 WHERE MS.ActionTaken = 4
								 AND ms.ActionTakenDate BETWEEN @StartDate AND @EndDate
						   )Short ON Short.SelectionID = MS.SelectionID
					   WHERE MS.ActionTaken = 3
						   AND MS.UserID in (Select * from @USERtbl)
						   AND S.CandidateID NOT IN (SELECT CandidateID From CandidatePortal WITH (NOLOCK) Where PortalNameID = 18)

			 UNION 
			 
				SELECT S.CandidateID,
							ISNULL(NULLIF(CONCAT(CM.FirstName, ' ', NULLIF(CONCAT(CM.LastName, ' '), ' ')), ''), cm.EMAIL) AS Candidate,
							S.RequirementID,
							RM.RequirementCode,
							CLM.ClientName AS Client,
							JTM.JobTitleText AS JobTitle,
    							'Interview' AS [Action],
							INTV.ActionTakenDate,
							mS.CreationDate AS TRWorkDate,
							ms.UserID,
							u.DisplayUserName AS TRName,
							--ISNULL(TLUM.DisplayUserName,'--') AS TLName
							CASE WHEN U.RoleID = 14 THEN ISNULL(u.DisplayUserName,'--') ELSE ISNULL(TLUM.DisplayUserName,'--') END AS TLName
							,5 ActionTaken
					   FROM MultipleSelection AS ms WITH (NOLOCK)
						   INNER JOIN SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
						   INNER JOIN Selection AS S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
						   INNER JOIN CandidateMaster AS cm WITH (NOLOCK) ON cm.CandidateID = s.CandidateID
						   INNER JOIN RequirementMaster AS rm WITH (NOLOCK) ON rm.RequirementID = s.RequirementID
						   INNER JOIN ClientMaster AS clm WITH (NOLOCK) ON rm.ClientID = clm.ClientID
						   LEFT OUTER JOIN JobTitleMaster AS jtm WITH (NOLOCK) ON rm.JobTitleID = jtm.JobTitleID
						   INNER JOIN ActionMaster AS am WITH (NOLOCK) ON am.ActionID = ms.ActionTaken
						   INNER JOIN UserMaster AS u WITH (NOLOCK) ON MS.UserID = u.UserID
						   LEFT JOIN UserReportAuthority AS URA WITH (NOLOCK) ON URA.UserID = ms.UserID
						   LEFT JOIN UserMaster AS TLUM WITH (NOLOCK) ON TLUM.UserID = URA.ParentUserID
						   INNER JOIN 
						   (
							 SELECT SelectionID, MS.ActionTaken, IM.InterviewDateTime AS ActionTakenDate FROM MultipleSelection MS WITH(NOLOCK) 
								INNER JOIN 
								 InterviewTXN ITXN WITH (NOLOCK) ON MS.MultipleSelectionID = ITXN.MultipleSelectionID
								 LEFT JOIN InterviewMaster IM WITH (NOLOCK) ON ITXN.InterviewID = IM.InterviewID
								 WHERE MS.ActionTaken = 5
								 AND IM.InterviewDateTime BETWEEN @StartDate AND @EndDate
						   )INTV ON INTV.SelectionID = MS.SelectionID
					   WHERE MS.ActionTaken = 3
						   AND MS.UserID in (Select * from @USERtbl)
						   AND S.CandidateID NOT IN (SELECT CandidateID From CandidatePortal WITH (NOLOCK) Where PortalNameID = 18)

			 UNION 

				 SELECT S.CandidateID,
					  ISNULL(NULLIF(CONCAT(CM.FirstName, ' ', NULLIF(CONCAT(CM.LastName, ' '), ' ')), ''), cm.EMAIL) AS Candidate,
					  S.RequirementID,
					  RM.RequirementCode,
					  CLM.ClientName AS Client,
					  JTM.JobTitleText AS JobTitle,
    					  'Rejected' AS [Action],
					  REJ.ActionTakenDate,
					  mS.CreationDate AS TRWorkDate,
					  ms.UserID,
					  u.DisplayUserName AS TRName,
					  --ISNULL(TLUM.DisplayUserName,'--') AS TLName
							CASE WHEN U.RoleID = 14 THEN ISNULL(u.DisplayUserName,'--') ELSE ISNULL(TLUM.DisplayUserName,'--') END AS TLName
					  ,9 ActionTaken			    
				FROM MultipleSelection AS ms WITH (NOLOCK)
					INNER JOIN SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
					INNER JOIN Selection AS S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
					INNER JOIN CandidateMaster AS cm WITH (NOLOCK) ON cm.CandidateID = s.CandidateID
					INNER JOIN RequirementMaster AS rm WITH (NOLOCK) ON rm.RequirementID = s.RequirementID
					INNER JOIN ClientMaster AS clm WITH (NOLOCK) ON rm.ClientID = clm.ClientID
					LEFT OUTER JOIN JobTitleMaster AS jtm WITH (NOLOCK) ON rm.JobTitleID = jtm.JobTitleID
					INNER JOIN ActionMaster AS am WITH (NOLOCK) ON am.ActionID = ms.ActionTaken
					INNER JOIN UserMaster AS u WITH (NOLOCK) ON MS.UserID = u.UserID
					LEFT JOIN UserReportAuthority AS URA WITH (NOLOCK) ON URA.UserID = ms.UserID
					LEFT JOIN UserMaster AS TLUM WITH (NOLOCK) ON TLUM.UserID = URA.ParentUserID
					INNER JOIN
					(
					   SELECT Ms.SelectionID  , MS.ActionTaken , ActionTakenDate
							   FROM MultipleSelection MS WITH (NOLOCK)
							   WHERE MS.ActionTakenDate BETWEEN @StartDate
								   AND @EndDate
								   AND ActionTaken = 9
					)REJ ON REJ.SelectionID = MS.SelectionID
				WHERE  
					MS.ActionTaken = 3
					AND MS.UserID in (Select * from @USERtbl)
					AND S.CandidateID NOT IN (SELECT CandidateID From CandidatePortal WITH (NOLOCK) Where PortalNameID = 18)
			  ) x ORDER BY   X.TLName,X.TRName,X.ActionTaken ASC;


	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

