--STg
CREATE PROCEDURE [Usp_Candidate_DuplicateSearchDetail] 
/*
Author		: Sandip Patel.
Updated On	: 14/09/2015
Description	: Duplicate Candidate Search details...............
Parameters	: Exec [Usp_Candidate_DuplicateSearchDetail]  
				@PageNo   = 1,
				@PageSize   = 100,
				@FirstName   = 'nehal',
				@LastName   = NULL,
				@Email   = 'nehalpatel.pi@gmail.com',
				@SSN   = NULL,
				@ContactNumber   = NULL,
				@JobTitle   = NULL,
				@ReqCode   = NULL,
				@Birthdate   = NULL
				
Test Cases 1
--------------
exec [Usp_Candidate_DuplicateSearchDetail]  
@PageNo  = 1,
@PageSize  = 100,
@FirstName  = NULL,--'Haresh',
@LastName  = NULL,--'patel',
@Email  = '*@hotmail.com',-- NULL,--'HIM1505@YAHOO.COM',
@SSN  = NULL,
@ContactNumber  =  NULL,---'9739843912',
@JobTitle  =  NULL,--'Software',
@ReqCode  = NULl,---'RCI-SA-4239855',
@Birthdate  = '2013/01/27 00:00:00'				
				
Test Cases 2
--------------
exec [Usp_Candidate_DuplicateSearchDetail]  
@PageNo  = 1,
@PageSize  = 100,
@FirstName  = 'nehal',
@LastName  = 'patel',
@Email  = '*@gmail.com',-- NULL,--'HIM1505@YAHOO.COM',
@SSN  = NULL,
@ContactNumber  =  NULL,
@JobTitle  =  'SQL',
@ReqCode  = NULl,---'RCI-SA-4239855',
@Birthdate  = NUll--'2013/01/27 00:00:00'				
								
				
*/
@PageNo INT = 1,
@PageSize INT = 10,
@FirstName VARCHAR(50) = NULL,
@LastName VARCHAR(50) = NULL,
@Email VARCHAR(255) = NULL,
@SSN VARCHAR(250) = NULL,
@ContactNumber VARCHAR(20) = NULL,
@JobTitle VARCHAR(200) = NULL,
@ReqCode VARCHAR(150) = NULL,
@Birthdate VARCHAR(50) = NULL
,@IsRAR Bit  = 0
,@OrderBy varchar(50)='CandidateID'
,@SortBy varchar(5)='DESC'
AS
BEGIN
  BEGIN TRY
    SET NOCOUNT ON

	create table #TempCandidate (CandidateID int)
    DECLARE @SCNT int =0 
    DECLARE @FirstRec INT
    
    SELECT @FirstRec = (@PageNo - 1) * @PageSize


	Create table #CandidateFName(CandidateID int)
	IF (@FirstName <> '' and @FirstName is not null)
	BEGIN 
		 
			Insert  into #CandidateFName
				SELECT CM.CandidateID FROM CandidateMaster CM WITH (NOLOCK)
				Where Contains(FirstName,@FirstName)
		 
		Set @SCNT = @SCNT +1
	END
	
	
	Create table #CandidateLName(CandidateID int)
	IF (@LastName <> '' and @LastName is not null)
	BEGIN 
		 
			Insert  into #CandidateLName
				SELECT CM.CandidateID FROM CandidateMaster CM WITH (NOLOCK)
				Where Contains(LastName,@LastName)
		 
		Set @SCNT = @SCNT +1
	END
 
	Create table #CandidateEmail(CandidateID int)
	IF (@Email <> '' and @Email is not null)
	BEGIN 
		 
			Insert  into #CandidateEmail
				SELECT CM.CandidateID FROM CandidateMaster CM WITH (NOLOCK)
				Where Contains(Email,@Email)
				Union 
				SELECT DISTINCT CandidateID From CandidateAdditionalEmail WITH (NOLOCK) WHERE CONTAINS(AdditionalEmail, @Email)
		 
		Set @SCNT = @SCNT +1
	END
 ----select * from #CandidateEmail
	Create table #CandidateSSN(CandidateID int)
	IF (@SSN <> '' and @SSN is not null)
	BEGIN
	 
			Insert  into #CandidateSSN
				SELECT CM.CandidateID FROM CandidateMaster CM WITH (NOLOCK)
				Where Contains(SSN,@SSN)
		 
		Set @SCNT = @SCNT +1
	END
	
 
	
	
	
	Create table #CandidateBirthdate(CandidateID int)
	IF (@Birthdate IS NOT NULL and @Birthdate <> '')
	BEGIN
	 
			Insert  into #CandidateBirthdate
				SELECT CM.CandidateID FROM CandidateMaster CM WITH (NOLOCK)
				Where Convert(Varchar(10),isnull(CM.Birthdate,'1900-01-01'),101)  =  Convert(Varchar(10),CONVERT(Date,@Birthdate),101)   
		 
		Set @SCNT = @SCNT +1
	END
	
	Create table #CandidatePhone (CandidateID int)
	IF (@ContactNumber IS NOT NULL and @ContactNumber <> '')
	BEGIN
			Insert  into #CandidatePhone
				SELECT  CandidateID
					FROM  CandidateMaster WITH (NOLOCK) Where Contains((Home,Mobile,Fax,Work,WorkExt), @ContactNumber)
		 
		Set @SCNT = @SCNT +1
	END
	
	Create table #CandidateReqCode(CandidateID int)
	IF (@ReqCode IS NOT NULL  and @ReqCode <> '')
	BEGIN
	 
			insert into #CandidateReqCode
			SELECT s.CandidateID
					FROM Selection s WITH (NOLOCK)
					INNER JOIN RequirementMaster AS KeyTblZipcode WITH (NOLOCK) ON KeyTblZipcode.RequirementID = s.RequirementID Where Contains(requirementcode, @ReqCode) 
		 
		Set @SCNT = @SCNT +1
	END
	
	
	Create table #CandidateJobtitle(CandidateID int)
	IF (@JobTitle IS NOT NULL  and @JobTitle <> '')
	BEGIN
	 
			insert into #CandidateJobtitle
				select CR.candidateID from  CandidateResume CR WITH (NOLOCK)
						INNER Join ResumeExperiences RE WITH (NOLOCK)on RE.ResumeID = CR.ResumeID
						INNER join ExperienceDetail ED WITH (NOLOCK) on ED.ExperiencesID = RE.ExperiencesID
						INNER JOIN ExperienceJobTitle EJT WITH (NOLOCK) on EJT.ExperienceDetailID = ED.ExperienceDetailID
						INNER JOIN JobTitleMaster AS KeyTblZip WITH (NOLOCK) ON KeyTblZip.JobTitleID = EJT.JobTitleID
						Where Contains(JobtitleText, @JobTitle) 
	 
		Set @SCNT = @SCNT + 1
	END		
	
	 
	
		--create table #HiredCandidate (CandidateID int)
			
		 
		--insert into #HiredCandidate
		--select CandidateID from Selection S WITH (NOLOCK) 
		--		INNER JOIN MultipleSelection MS WITH (NOLOCK) ON S.SelectionID=MS.SelectionID
		--		LEFT JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID
		--		LEFT JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAT.OfferAcceptedID = OAM.OfferAcceptedID
		--		LEFT JOIN HiringStatusMaster HSM WITH (NOLOCK) ON OAM.HiringStatusID = HSM.HiringStatusID
		--	where HSM.HiringStatusID = 2 
		--union 
		--	select EM.CandidateID from EmploymentMaster EM  WITH(NOLOCK)
		--		inner join EmploymentOfferAcceptedTXN EOAT  WITH(NOLOCK)
		--			on EM.EmploymentMasterID=EOAT.EmploymentMasterID
		--		inner join 	 EmploymentProjectStatusDetail EPS  WITH(NOLOCK)
		--			on EPS.EmploymentOATXNID=EOAT.EmploymentOATXNID
		--		where EPS.EmploymentProjectStatusMasterID=2
		--union 

		--	SELECT candidateID
		--			FROM CandidateFlag  WITH (NOLOCK)
		--			WHERE FlagID IN (4,8,11)
	 
 
 		
 	;with CTE as(
 		Select  row_number() over(partition by x.CandidateID  Order by x.CandidateID) RN, x.CandidateID
		from ( 		
 		Select * from #CandidateFName----
		union all
		Select * from #CandidatePhone--
		union all
		Select * from #CandidateReqCode--
		union all
		Select * from #CandidateJobtitle--
		union all
		Select * from #CandidateLName---
		union all
		Select * from #CandidateEmail
		union all
		Select * from #CandidateSSN
		union all
		Select * from #CandidateBirthdate
		)X
	)
	insert into #TempCandidate
	Select   CTE.CandidateID  from CTE  where RN = @SCNT

	----select * from #TempCandidate


			 
	 				SELECT CM.CandidateID 
					,ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),EMAIL)AS CandidateName
					,isnull(CityM.CityName, '')+','+ isnull(SM.StateShortName, '') +','+ isnull(ZM.ZIPCode, '') AS CandidateAddress
					,CM.Email
					,CM.Home
					,CM.Fax
					,CM.Mobile
					,CM.Work
					,CM.WorkExt
					,CM.CreatedDate
					,STUFF((
							SELECT ', ' + sm.SkillName
							FROM SkillMaster SM WITH (NOLOCK)
							INNER JOIN SkillDetail SD WITH (NOLOCK) ON SD.SkillID = SM.SkillID
							INNER JOIN ResumeSkills RS WITH (NOLOCK) ON RS.SkillsID = SD.SkillsID
							INNER JOIN CandidateResume CR WITH (NOLOCK) ON CR.ResumeID = RS.ResumeID
							WHERE CR.CandidateID = Cm.CandidateID FOR XML Path('')
							), 1, 1, '') AS CandidateSkills
					,cand.SubmissionHistory
					,COUNT(1) OVER () AS TotalCount
					,IsHotListed = CASE WHEN (FLAGS.hotlisted>= 1)
												THEN 1 ELSE 0 END
					,IsDNC = CASE WHEN (FLAGS.DNC>= 1)
										THEN 1 ELSE 0 END
					,CM.VerifiedByEmail --------------•	For Task:   Task 1462:Highlight Invalid Emails
					,PreferredCity = STUFF((SELECT ', ' + RCityM.CityName FROM CandidateRelocation CRL 
												LEFT JOIN CityMaster RCityM WITH (NOLOCK) ON RCityM.CityID = CRL.CityID
												WHERE CRL.CandidateID = tt.CandidateID
												FOR XML PATH ('')),1,2,'')
					,PreferredState = STUFF((SELECT ', ' + RSM.StateName FROM CandidateRelocation CRL 
												LEFT JOIN StateMaster RSM WITH (NOLOCK) ON  RSM.StateID = CRL.StateID 
												WHERE CRL.CandidateID = tt.CandidateID
												FOR XML PATH ('')),1,2,'')
					,CM.ProfileUpdatedOn as ProfileupdatedDate
				FROM #TempCandidate tt inner join  CandidateMaster CM WITH (NOLOCK) ON tt.CandidateID = CM.CandidateID
				left JOIN CandidateResume CR WITH (NOLOCK) ON CR.CandidateID = CM.CandidateID
				Left join candidateCONtacttxn CCT WITH (NOLOCK) ON CM.CandidateID = CCT.candidateID
				Left join  AddressMaster AM WITH (NOLOCK) ON AM.addressID = CCT.addressID
				Left join  Zipcodemaster ZM WITH (NOLOCK) ON AM.ZipCodeID = ZM.zipcodeID
				Left join  CityMaster CityM WITH (NOLOCK) ON CityM.CityID = ZM.CityID
				Left join  StateMaster SM WITH (NOLOCK) ON SM.StateID = CityM.StateID
				LEFT OUTER JOIN 
					(
						SELECT s.CandidateID,COUNT(1) AS SubmissionHistory
						FROM Selection S WITH (NOLOCK)INNER JOIN MultipleSelection MS WITH (NOLOCK) ON s.SelectionID = MS.SelectionID
						where ms.ActionTaken>=3	GROUP BY s.CandidateID
					) 
					AS cand ON cand.CandidateID = CM.CandidateID
				LEFT OUTER JOIN (SELECT CandidateID
								,Sum(case when cfg.Flagid=5 then 1 else 0 end) hotlisted
								,Sum(case when cfg.Flagid=14 then  1 else 0 end) DNC
								 FROM CandidateFlag cfg WITH (NOLOCK)
                                      WHERE  cfg.FlagID IN( 5,14) 
									  GROUP BY cfg.CandidateID
									  ) FLAGS on FLAGS.CandidateID=cm.CandidateID
				 Where   
				 NOT EXISTS  
             (
                 SELECT 1
                 FROM vw_HiredCandidateList a
                 WHERE a.CandidateID = CM.CandidateID
             )
					
				 	AND NOT EXISTS (
						SELECT CandidateID
						FROM [vw_FlagCandidateList] a1 WITH(NOLOCK)
						WHERE a1.CandidateID = CM.CandidateID
						)
					AND CM.IsRAR = @IsRAR
				ORDER BY 				
					CASE WHEN @OrderBy = 'Email' and @SortBy='ASC' THEN Email
						END ASC,
					CASE WHEN @OrderBy = 'Email' and @SortBy='DESC' THEN Email
						END DESC, 
					CASE WHEN @OrderBy = 'FirstName' and @SortBy='ASC'  THEN FirstName
						END ASC,
					CASE WHEN @OrderBy = 'FirstName' and @SortBy='DESC' THEN FirstName
						END DESC,
					CASE WHEN @OrderBy = 'CandidateID' and @SortBy='ASC'  THEN CM.CandidateID
						END ASC,
					CASE WHEN @OrderBy = 'CandidateID' and @SortBy='DESC' THEN CM.CandidateID
						END DESC,
					CASE WHEN @OrderBy = 'ProfileUpdatedOn' and @SortBy='ASC'  THEN  CM.ProfileUpdatedOn 
						    END ASC,
					CASE WHEN @OrderBy = 'ProfileUpdatedOn' and @SortBy='DESC' THEN  CM.ProfileUpdatedOn 
						    END DESC
				
				OFFSET @FirstRec Rows

				FETCH NEXT @PageSize Rows ONLY
				OPTION (RECOMPILE);
		 
				
	drop table #CandidateJobtitle
	drop table #CandidatePhone
	drop table #CandidateReqCode
	---drop table #HiredCandidate
	drop table #CandidateFName
	drop table #CandidateLName
	drop table #CandidateEmail
	drop table #CandidateSSN
	drop table #CandidateBirthdate
	drop table #TempCandidate

    SET NOCOUNT OFF

  END TRY
  BEGIN CATCH
    
    EXEC uspErrorHandling
  END CATCH;
END

GO

