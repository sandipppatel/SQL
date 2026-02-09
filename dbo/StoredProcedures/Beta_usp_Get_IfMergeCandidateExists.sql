CREATE PROCEDURE [Beta_usp_Get_IfMergeCandidateExists] 
--======================================================
--	Author		: Ravisha Joshi
--	Updated On	: 11 Mar 2024
--	Description	: check if candidate has any other candidate to merge
--	Parameters	: 
/*
		  Exec [Beta_usp_Get_IfMergeCandidateExists] 
			 @CandidateId  = 1		
			 @IsMergeCandidate	 

		  Exec [Beta_usp_Get_IfMergeCandidateExists] 1, @IsMergeCandidate
--==================================================================*/
 @CandidateId	INT	= 0
 ,@IsMergeCandidate BIT OUTPUT 
AS
BEGIN
	BEGIN TRY
		BEGIN
			SET NOCOUNT ON;		
			  
			--=========================================
			
			DECLARE @TalenShowCaseFlag int = 27 --as per production data
  			--DECLARE @RoleID INT = (SELECT RoleID FROM UserMaster WITH(NOLOCK) WHERE UserID=@UserID)
  			
  			----Delete Temp if Exists  		
  			IF OBJECT_ID('tempdb..#CandidateList') IS NOT NULL
  				BEGIN
  					DROP TABLE #CandidateList
  				END 
			IF OBJECT_ID('tempdb..#tmpZip') IS NOT NULL
				BEGIN
					DROP TABLE #tmpZip
				END 		 
		
  			CREATE TABLE #CandidateList(CandidateID INT)			
  
  			-----==============Insert into Search Query log Table.==================================================
  			--DECLARE  @SearchQueryLogIdVal TABLE (SearchQueryLogId INT)
  
  			--INSERT INTO @SearchQueryLogIdVal(SearchQueryLogId)	
  			--EXEC [dbo].[usp_IU_SearchQueryLog] 
  			--	@SearchQueryLogId  = 0,
  			--	@StoredProcName  = 'Beta_usp_Candidate_BasicDetails',
  			--	@SearchString = @SearchString,
  			--	@UserID = @UserID		
     		
  			--==============Insert into Temp Table.==================================================			
			
			DECLARE @MobilePhoneNumber varchar(255)= (Select Mobile from CandidateMaster  WITH (NOLOCK)  WHERE CandidateId = @CandidateId)
			,@HomePhoneNumber varchar(255)= (Select Home from CandidateMaster  WITH (NOLOCK)  WHERE CandidateId = @CandidateId)
			,@WorkPhoneNumber varchar(255)= (Select Work from CandidateMaster  WITH (NOLOCK)  WHERE CandidateId = @CandidateId)
			,@Address1 varchar(200), @Address2 varchar(200), @ZipCodeID INT, @CountryID INT
			 
			 SELECT @Address1 = Address1,
					@Address2 = Address2,
					@ZipCodeID = ZIPCodeID,
					@CountryID = CountryID
			 FROM Beta_vw_AddressDetail ad WITH(NOLOCK)
			 INNER JOIN CandidateContactTxn cct WITH(NOLOCK) ON cct.AddressID = ad.AddressID
			 WHERE CandidateID = @CandidateId
			 			  					
			-- Search By Email			
  			INSERT INTO  #CandidateList( CandidateID)		
  			select DISTINCT CandidateID FROM CandidateMaster CBS WITH (NOLOCK)  
  								WHERE Email IS NOT NULL AND Email <> '' AND Email = (Select Email from CandidateMaster  WITH (NOLOCK) WHERE CandidateId = @CandidateId)
									AND CandidateID <> @CandidateId 
									  	
			INSERT INTO  #CandidateList( CandidateID)	
				SELECT   CandidateID FROM CandidateAdditionalEmail CBS WITH (NOLOCK)  
  								WHERE AdditionalEmail IS NOT NULL AND AdditionalEmail <> '' AND
									 AdditionalEmail = (Select Email from CandidateMaster  WITH (NOLOCK) WHERE CandidateId = @CandidateId) 
									AND CandidateID <> @CandidateId
								
			--Search By Phone Number
			IF ((@MobilePhoneNumber IS NOT NULL AND @MobilePhoneNumber <> '') OR (@HomePhoneNumber IS NOT NULL AND @HomePhoneNumber <> '')
						OR (@WorkPhoneNumber IS NOT NULL AND @WorkPhoneNumber <> ''))
			BEGIN
				INSERT INTO  #CandidateList( CandidateID)		
  					select DISTINCT CandidateID FROM CandidateMaster CBS WITH (NOLOCK)  
  									WHERE (Mobile IN (@MobilePhoneNumber,@HomePhoneNumber,@WorkPhoneNumber)
										OR Home IN (@MobilePhoneNumber,@HomePhoneNumber,@WorkPhoneNumber)
										OR Work IN (@MobilePhoneNumber,@HomePhoneNumber,@WorkPhoneNumber))
									 AND CandidateID <> @CandidateId
			END							
			
			--Search by SSN
  			INSERT INTO  #CandidateList( CandidateID)		
  			select DISTINCT CandidateID FROM CandidateMaster CBS WITH (NOLOCK)  
  								WHERE SSN = (SELECT SSN FROM CandidateMaster  WITH (NOLOCK)  WHERE CandidateID = @CandidateId)
								AND CandidateID <> @CandidateId AND SSN IS NOT NULL AND SSN <> ''
			
			
			--Search by Address
			--IF ((@Address1 IS NOT NULL AND @Address1 <> '') OR (@Address2 IS NOT NULL AND @Address2 <> ''))
			--BEGIN
			--	INSERT INTO  #CandidateList( CandidateID)		
  	--			select DISTINCT CandidateID FROM CandidateContactTxn CCT WITH (NOLOCK) 
			--						INNER JOIN Beta_vw_AddressDetail ad WITH(NOLOCK) ON CCT.AddressID = ad.AddressID
  	--								WHERE (ad.Address1 LIKE '%' + @Address1 + '%' 
			--						OR ad.Address1 LIKE '%' + @Address2 + '%'
			--						OR ad.Address2 LIKE '%' + @Address1 + '%' 
			--						OR ad.Address2 LIKE '%' + @Address2 + '%')
			--						AND ZIPCodeID = @ZipCodeID
			--						AND CountryID = @CountryID
			--						AND CandidateID <> @CandidateId	
			--END					
			
  	--		IF EXISTS (SELECT DISTINCT CandidateID FROM #CandidateList)
			--BEGIN
			--	 --Insert the candidate itself
			--	 INSERT INTO  #CandidateList(CandidateID) VALUES (@CandidateId);
			--END
			--====================================================================
			--Delete Temp if Exists
			
			IF OBJECT_ID('tempdb..#FinalList') IS NOT NULL
				BEGIN
					DROP TABLE #FinalList
				END 
			 CREATE TABLE #FinalList (ID INT IDENTITY(1,1) PRIMARY KEY, CandidateID INT, TotalCNT INT)	 
			----==================================================================
			--Select * FROM #CandidateList tt

			--REMOVE Duplicate 		
				
			;WITH CandidateIDs  AS 
			(
				SELECT DISTINCT tt.CandidateID 
				FROM #CandidateList tt  
			),CList as(
				Select C.CandidateID, Count(1) OVER() as TotalCNT
					from CandidateIDs C
						LEFT JOIN candidateCONtacttxn CCT1 WITH (NOLOCK) ON C.CandidateID = CCT1.candidateID				
						LEFT JOIN Beta_vw_AddressDetail AM1 WITH (NOLOCK) ON AM1.addressID = CCT1.addressID
				WHERE NOT EXISTS
							  (Select 1 from CandidateFlag CF WITH (NOLOCK)  
								WHERE CF.FlagID IN (8,11,14) AND CF.CandidateID=C.CandidateID
							  )
				)
			INSERT INTO #FinalList(CandidateID, TotalCNT)
			Select CC.CandidateID, CC.TotalCNT FROM CList CC
			INNER JOIN CandidateMaster CM1 WITH (NOLOCK) ON CC.CandidateID = CM1.CandidateID
			ORDER BY CM1.ProfileUpdatedOn  DESC				
			--OFFSET @FirstRec Rows
			--FETCH NEXT @PageSize Rows ONLY
			--OPTION (RECOMPILE);		


			 --Select * from #FinalList
			 ---==================================================================	
			 
			IF EXISTS (SELECT 1			
				FROM #FinalList  ttt 
				INNER JOIN CandidateMaster CM WITH (NOLOCK) on cm.CandidateID=ttt.CandidateID)
			BEGIN
				SELECT @IsMergeCandidate = 1;
			END
			ELSE
			BEGIN
				SELECT @IsMergeCandidate = 0;
			END
				

			DROP TABLE #CandidateList
			DROP TABLE #FinalList

		  --	UPDATE SearchQueryLog WITH(UPDLOCK) 
				--SET ComplationDate = Getdate() 
				--Where SearchQueryLog.SearchQueryLogId in (Select SearchQueryLogId FROM @SearchQueryLogIdVal );


			SET NOCOUNT OFF;
		END
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
		--UPDATE SearchQueryLog WITH(UPDLOCK) 
		--	SET ComplationDate = Getdate() 
		--	 Where SearchQueryLog.SearchQueryLogId in (Select SearchQueryLogId FROM @SearchQueryLogIdVal );
		 
		IF OBJECT_ID('tempdb..#FinalList') IS NOT NULL
		BEGIN
			DROP TABLE #FinalList
		END 
		IF OBJECT_ID('tempdb..#CandidateList') IS NOT NULL
  		BEGIN
  			DROP TABLE #CandidateList
  		END 			   
		 

	END CATCH;
END

GO

