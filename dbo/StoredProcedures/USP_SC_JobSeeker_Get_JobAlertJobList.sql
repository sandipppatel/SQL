 
CREATE PROCEDURE [dbo].[USP_SC_JobSeeker_Get_JobAlertJobList]  
-- ============================================= 
/* 
Author		 :	Vishakha thorave 
Created date :  28 th April 2022 
Description  :	Get JobAlert Job List 
Parameter	 :	EXEC [USP_SC_JobSeeker_Get_JobAlertJobList] 1,10,1,9 
*/ 
-- ============================================= 
@PageNo INT= 1, 
@PageSize INT= 10, 
@JobAlertId Int = 0, 
@CandidateId Int = 0 
AS 
    BEGIN 
        BEGIN TRY 
            SET NOCOUNT ON; 

			exec USP_SC_JobSeeker_Get_JobAlertTxnResult 
				@JobAlertId = @JobAlertId,
				@CandidateId = @CandidateId, 
				@PageNo = @PageNo,
				@PageSize = @PageSize;

			-- 	DECLARE  @FirstRecord int	 
	     	--     SET @FirstRecord = (@PageNo - 1) * @PageSize; 
 
			-- 	DECLARE @TotalCount int = 0; 
			-- 	DECLARE @Keyword VARCHAR(100) =NULL; 
			-- 	DECLARE @JobTypeID INT = 0; 
			-- 	DECLARE @Cnt INT=0 
 
			-- 	CREATE TABLE #BasicSearchRequirement (RequirementID INT);     
			-- 	CREATE TABLE #BasicKeywordsRequirement (RequirementID INT);     
				 
			-- 	CREATE TABLE #BasicRemoteRequirement (RequirementID INT); 
			-- 	CREATE TABLE #BasicCategoryRequirement (RequirementID INT); 
 
			-- 	CREATE TABLE #BasicCityRequirement (RequirementID INT);     
			-- 	CREATE TABLE #BasicStateRequirement (RequirementID INT);     
			-- 	CREATE TABLE #BasicZipcodeRequirement (RequirementID INT);     
			-- 	CREATE TABLE #BasicCountryRequirement (RequirementID INT);     
 
			-- 	Select @Keyword = Keyword ,@JobTypeID = JobTypeID from CandidateJobAlert WITH(NOLOCK) where CandidateJobAlertID = @JobAlertId 
 
			-- 	Insert into #BasicSearchRequirement(RequirementID)   
			-- 	SELECT RM.RequirementID   
			-- 	FROM RequirementStatusTxn CTE WITH(NOLOCK)   
			-- 		INNER JOIN .RequirementMaster RM WITH(NOLOCK)  
			-- 			ON RM.RequirementID=CTE.RequirementID 
			-- 		INNER JOIN JobTypeMaster JTM WITH(NOLOCK)  
			-- 			ON JTM.JobTypeID=RM.JobTypeID 
			-- 	WHERE StatusID = 1 AND((ISNULL(@JobTypeID,0)>0 AND RM.JobTypeID=@JobTypeID) OR (ISNULL(@JobTypeID,0)=0 AND 1=1)) 
 
				 
				 
			-- 	IF(@Keyword IS NOT NULL AND @Keyword<>'' AND @Keyword<>'""') 
			-- 		BEGIN 
			-- 			INSERT INTO #BasicKeywordsRequirement(RequirementID) 
			-- 			SELECT RM.RequirementID 
			-- 			FROM RequirementMaster RM with (nolock) 
			-- 				INNER JOIN #BasicSearchRequirement RR ON RR.RequirementID=RM.RequirementID 
			-- 			    INNER JOIN JobTitleMaster JT with (nolock)  
			-- 					ON JT.JobTitleID = RM.JobTitleID 
			-- 			   WHERE JT.JobTitleText like '%'+@Keyword+'%'	 
			-- 		END 
			-- 	ELSE 
			-- 		BEGIN 
			-- 			INSERT INTO #BasicKeywordsRequirement(RequirementID) 
			-- 			SELECT RequirementID 
			-- 			FROM #BasicSearchRequirement  
			-- 		END 
 
			-- 	IF EXISTS(select 1 from CandidateJobAlertRemoteOptionTypeTxn WITH(NOLOCK) Where CandidateJobAlertID = @JobAlertId) 
			-- 		BEGIN 
			-- 			INSERT INTO #BasicRemoteRequirement(RequirementID) 
			-- 			SELECT RM.RequirementID 
			-- 			FROM RequirementMaster RM with (nolock) 
			-- 				INNER JOIN #BasicSearchRequirement RR ON RR.RequirementID=RM.RequirementID 
			-- 			WHERE RM.RemoteOptionTypeID IN ( SELECT RemoteOptionTypeID FROM CandidateJobAlertRemoteOptionTypeTxn WITH(NOLOCK) 
			-- 				 WHERE CandidateJobAlertID = @JobAlertId) 
			-- 		END 
			-- 	ELSE 
			-- 		BEGIN 
			-- 			INSERT INTO #BasicRemoteRequirement(RequirementID) 
			-- 			SELECT RequirementID 
			-- 			FROM #BasicSearchRequirement  
			-- 		END 
 
			-- IF EXISTS(select 1 from CandidateJobAlertCategoryTxn WITH(NOLOCK) Where CandidateJobAlertID = @JobAlertId) 
			-- 	BEGIN 
			-- 		INSERT INTO #BasicCategoryRequirement(RequirementID) 
			-- 		SELECT RM.RequirementID 
			-- 		FROM RequirementMaster RM with (nolock) 
			-- 			INNER JOIN #BasicSearchRequirement RR ON RR.RequirementID=RM.RequirementID 
			-- 		WHERE  RM.CategoryID IN ( select CategoryID FROM CandidateJobAlertCategoryTxn WITH(NOLOCK) 
			-- 			 WHERE CandidateJobAlertID = @JobAlertId) 
			-- 	END 
			-- ELSE 
			-- 	BEGIN 
			-- 		INSERT INTO #BasicCategoryRequirement(RequirementID) 
			-- 		SELECT RequirementID 
			-- 		FROM #BasicSearchRequirement  
			-- 	END 
			 
			-- IF EXISTS(select 1 from CandidateJobAlertLocationTxn WITH(NOLOCK) Where CandidateJobAlertID = @JobAlertId AND CityID IS NOT NULL) 
			-- 	BEGIN 
			-- 		INSERT INTO #BasicCityRequirement(RequirementID) 					SELECT RM.RequirementID 
			-- 		FROM RequirementMaster RM with (nolock) 
			-- 		INNER JOIN RequirementLocation RL WITH (NOLOCK)  
			-- 			ON RL.RequirementID = rm.RequirementID 
			-- 		INNER JOIN	AddressMaster AM WITH (NOLOCK)  
			-- 			ON RL.AddressID = AM.AddressID 
			-- 		INNER JOIN	vw_SC_AddressDetail vw_Add WITH (NOLOCK)  
			-- 			ON vw_add.AddressID=AM.AddressID 
			-- 		WHERE  vw_add.CityID IN ( select CityID FROM CandidateJobAlertLocationTxn WITH(NOLOCK) 
			-- 			 WHERE CandidateJobAlertID = @JobAlertId) 
			-- 	END 
			-- ELSE 
			-- 	BEGIN 
			-- 		INSERT INTO #BasicCityRequirement(RequirementID) 
			-- 		SELECT RequirementID 
			-- 		FROM #BasicSearchRequirement  
			-- 	END 
			-- IF EXISTS(SELECT 1 from CandidateJobAlertLocationTxn WITH(NOLOCK) WHERE CandidateJobAlertID = @JobAlertId AND StateID IS NOT NULL) 
			-- 	BEGIN 
			-- 		INSERT INTO #BasicStateRequirement(RequirementID) 
			-- 		SELECT RM.RequirementID 
			-- 		FROM RequirementMaster RM with (nolock) 
			-- 		INNER JOIN RequirementLocation RL WITH (NOLOCK)  
			-- 			ON RL.RequirementID = rm.RequirementID 
			-- 		INNER JOIN	AddressMaster AM WITH (NOLOCK)  
			-- 			ON RL.AddressID = AM.AddressID 
			-- 		INNER JOIN	vw_SC_AddressDetail vw_Add WITH (NOLOCK)  
			-- 			ON vw_add.AddressID=AM.AddressID 
			-- 		WHERE  vw_add.StateID IN ( SELECT StateID FROM CandidateJobAlertLocationTxn WITH(NOLOCK) WHERE CandidateJobAlertID = @JobAlertId) 
			-- 	END 
			-- ELSE 
			-- 	BEGIN 
			-- 		INSERT INTO #BasicStateRequirement(RequirementID) 
			-- 		SELECT RequirementID 
			-- 		FROM #BasicSearchRequirement  
			-- 	END 
				 
			-- IF EXISTS(SELECT 1 from CandidateJobAlertLocationTxn WITH(NOLOCK) WHERE CandidateJobAlertID = @JobAlertId AND CountryID IS NOT NULL) 
			-- 	BEGIN 
			-- 		INSERT INTO #BasicCountryRequirement(RequirementID) 
			-- 		SELECT RM.RequirementID 
			-- 		FROM RequirementMaster RM with (nolock) 
			-- 		INNER JOIN RequirementLocation RL WITH (NOLOCK)  
			-- 			ON RL.RequirementID = rm.RequirementID 
			-- 		INNER JOIN	AddressMaster AM WITH (NOLOCK)  
			-- 			ON RL.AddressID = AM.AddressID 
			-- 		INNER JOIN	vw_SC_AddressDetail vw_Add WITH (NOLOCK)  
			-- 			ON vw_add.AddressID=AM.AddressID 
			-- 		WHERE  vw_add.CountryID IN ( SELECT CountryID FROM CandidateJobAlertLocationTxn WITH(NOLOCK) WHERE CandidateJobAlertID = @JobAlertId) 
			-- 	END 
			-- ELSE 
			-- 	BEGIN 
			-- 		INSERT INTO #BasicCountryRequirement(RequirementID) 
			-- 		SELECT RequirementID 
			-- 		FROM #BasicSearchRequirement  
			-- 	END 
			-- IF EXISTS(SELECT 1 from CandidateJobAlertLocationTxn WITH(NOLOCK) WHERE CandidateJobAlertID = @JobAlertId AND ZIPCode IS NOT NULL) 
			-- 	BEGIN 
			-- 		INSERT INTO #BasicZipcodeRequirement(RequirementID) 
			-- 		SELECT RM.RequirementID 
			-- 		FROM RequirementMaster RM with (nolock) 
			-- 		INNER JOIN RequirementLocation RL WITH (NOLOCK)  
			-- 			ON RL.RequirementID = rm.RequirementID 
			-- 		INNER JOIN	AddressMaster AM WITH (NOLOCK)  
			-- 			ON RL.AddressID = AM.AddressID 
			-- 		INNER JOIN	vw_SC_AddressDetail vw_Add WITH (NOLOCK)  
			-- 			ON vw_add.AddressID=AM.AddressID 
			-- 		WHERE  vw_add.ZIPCodeID IN ( SELECT ZIPCode FROM CandidateJobAlertLocationTxn WITH(NOLOCK) 
			-- 			 WHERE CandidateJobAlertID = @JobAlertId) 
			-- 	END 
			-- ELSE 
			-- 	BEGIN 
			-- 		INSERT INTO #BasicZipcodeRequirement(RequirementID) 
			-- 		SELECT RequirementID 
			-- 		FROM #BasicSearchRequirement  
			-- 	END 
	  
				 
			--      select 
			-- 	      JT.JobTitleText 
			--           ,JTM.JobTypeText 
			-- 	      ,OTM.DisplayCaption RemoteOptionType 
			-- 	      ,Rm.RequirementDuration 
			-- 	      ,Rm.RequirementID 
			-- 	      ,DM.DepartmentName 
			-- 	      ,CM.ClientName 
			-- 	      ,vw_Add.BaseAddress as Location 
			-- 	      ,RM.CreatedDate  
			-- 	      ,CM.ClientID 
			-- 		  ,COUNT(0)Over() TotalCount 
			-- 	      ,(select top 1 JobActivityDate  
			-- 		         from CandidateRequirementActivityTxn RA  
			-- 	         where RA.CandidateID = @CandidateId  
			-- 			     and RA.RequirementID = RM.RequirementID 
			-- 	         order by JobActivityDate desc) ViewDate 
			-- 			 ,TalentChannelID=3 
            --     from  #BasicSearchRequirement k 
			-- 	INNER JOIN #BasicKeywordsRequirement keyw 
			-- 		ON keyw.RequirementID=k.RequirementID  
			-- 	 INNER JOIN #BasicRemoteRequirement remo    
			-- 		ON remo.RequirementID=k.RequirementID     
			-- 	INNER JOIN #BasicCategoryRequirement tcat    
			-- 		ON tcat.RequirementID=k.RequirementID    
			-- 	INNER JOIN #BasicCityRequirement c    
			-- 		ON c.RequirementID=k.RequirementID   
			-- 	INNER JOIN #BasicStateRequirement tstate    
			-- 		ON tstate.RequirementID=k.RequirementID 
			-- 	INNER JOIN #BasicZipcodeRequirement tzip    
			-- 		ON tzip.RequirementID=k.RequirementID  
			-- 	INNER JOIN #BasicCountryRequirement tcoun   
			-- 		ON tcoun.RequirementID=k.RequirementID  
 
			-- 	 INNER JOIN RequirementMaster RM WITH (NOLOCK)    
			-- 		ON k.RequirementID = RM.RequirementID     
			--     LEFT JOIN JobTitleMaster JT with (nolock)  
			--           on JT.JobTitleID = RM.JobTitleID 
			--     LEFT JOIN JobTypeMaster JTM with (nolock)  
			--           on JTM.JobTypeID = RM.JobTypeID 
			--     LEFT JOIN RemoteOptionTypeMaster OTM with (nolock)  
			--           on OTM.RemoteOptionTypeID = RM.RemoteOptionTypeID 
			--     LEFT JOIN DepartmentMaster DM with (nolock)  
			--           on DM.DepartmentID = RM.DepartmentID 
			--     LEFT OUTER JOIN ClientMaster CM WITH (NOLOCK)  
			--           ON CM.ClientID = RM.ClientID 
			--     LEFT JOIN RequirementLocation RL WITH (NOLOCK)  
			--           ON RL.RequirementID = rm.RequirementID 
			--     LEFT JOIN vw_SC_AddressDetail vw_Add WITH (NOLOCK)  
			--           ON vw_add.AddressID=RL.AddressID 
			-- 		    order by rm.RequirementID  
			--     Offset @FirstRecord ROWS FETCH NEXT @PageSize ROWS ONLY 	 
 
			-- 	DROP TABLE  #BasicSearchRequirement      
			-- 	DROP TABLE  #BasicKeywordsRequirement				 
			-- 	DROP TABLE  #BasicRemoteRequirement  
			-- 	DROP TABLE  #BasicCategoryRequirement  
			-- 	DROP TABLE  #BasicCityRequirement  
			-- 	DROP TABLE  #BasicStateRequirement     
			-- 	DROP TABLE  #BasicZipcodeRequirement     
			-- 	DROP TABLE  #BasicCountryRequirement    
 
    END TRY 
        BEGIN CATCH 
 EXEC uspErrorHandling; 
        END CATCH; 
    END;

GO

