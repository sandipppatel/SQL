


CREATE PROCEDURE [dbo].[Usp_Candidate_FilterDetails]
	/*
Author		: Sandip PAtel
Updated On	: 09/09/2015
Description	: Fetch Basic Details for Candidate...
Parameters	: Exec [Usp_Candidate_FilterDetails] 1,800,  '4087182461',0,8

Exec [Usp_Candidate_FilterDetails] 1,800, '',1,15,1
		1,800, 'chaitanyasunkara.bo@gmail.com',0,15,0
*/

----SELECT * FROM PortalNameMaster 
----SELECT * FROM FlagmASTER

--DECLARE	
	 @PageNo INT = 1
	,@PageSize INT = 10
	,@SearchString VARCHAR(2000) = '""'
	,@FilterBy INT = 0
	,@CandidateFlagStatus INT = 0
	,@OrderBy varchar(50)='ProfileUpdatedOn'
	,@SortBy varchar(5)='DESC'
AS
BEGIN
	BEGIN TRAN
		BEGIN TRY
			BEGIN
			SET NOCOUNT ON

			SET @SearchString = LTRIM(RTRIM(@SearchString)) 
			IF @SearchString IS NULL OR @SearchString = '' 
				BEGIN 
					SET @SearchString = '""' 
				END

			DECLARE @FirstRec INT

			SELECT @FirstRec = (@PageNo - 1) * @PageSize
			declare @IsRAR bit=0
			declare @IsVeteran bit = 0

			IF @CandidateFlagStatus = 16 OR @CandidateFlagStatus = 17
				BEGIN
					SET @IsVeteran = 1
				END
			
			IF @CandidateFlagStatus = 15 
				BEGIN
					set @IsRAR=1
				end
			
			IF OBJECT_ID('tempdb..#candidate') IS NOT NULL
				BEGIN
				    DROP TABLE #candidate
				END

			CREATE TABLE #candidate (RowID INT IDENTITY(1, 1),CandidateID INT)
			--Select   @SearchString = dbo.udf_ProperStringforFullTextSearch(@SearchString)

			IF @FilterBy = 1 --Only Email
				BEGIN
					IF @CandidateFlagStatus = 10 -- specific condition for 'ALL flag' which includes all flags except 'Blacklist'.
						BEGIN
							PRINT 'only email'

							INSERT #candidate
							SELECT DISTINCT CM.CandidateID
							FROM [CandidateMaster] CM WITH (NOLOCK)
							--INNER JOIN CandidateFlag CF WITH (NOLOCK) ON CF.CandidateID = CM.CandidateID
							--INNER JOIN FlagMaster FM WITH (NOLOCK) ON FM.FlagID = CF.FlagID
							WHERE CONTAINS (
									CM.Email
									,@SearchString
									)
								  AND CM.CandidateID NOT IN (SELECT CandidateID FROM CandidateFlag WITH (NOLOCK)  WHERE FlagID IN (8,11,14,12))
							UNION 
							SELECT DISTINCT CAE.CandidateID From CandidateAdditionalEmail CAE WITH (NOLOCK) WHERE CONTAINS(CAE.AdditionalEmail, @SearchString)	
										AND CAE.CandidateID NOT IN (SELECT CF.CandidateID FROM CandidateFlag CF WITH (NOLOCK)  WHERE FlagID IN (8,11,14,12))				
								--AND CF.FlagID IN (1,2,3,4,5,6,7,9,12,13,8,11)
							--and not exists(select tt.CandidateID from #candidate tt where tt.CandidateID=cm.CandidateID)
					 
						END
				    ELSE
						BEGIN
							PRINT 'only email else'

							--IF @CandidateFlagStatus = 16 OR @CandidateFlagStatus = 17
							IF @IsVeteran = 1
								BEGIN					
									IF @CandidateFlagStatus = 16 
										BEGIN 
											SET @CandidateFlagStatus = 12
										END				
									ELSE
										BEGIN
											SET @CandidateFlagStatus = 11
										END
									IF (@SearchString IS NULL OR @SearchString = '' OR @SearchString = '""')
										BEGIN
											INSERT #candidate
											SELECT DISTINCT CM.CandidateID
												FROM [CandidateMaster] CM WITH (NOLOCK) 
												LEFT OUTER JOIN [CandidatePortal] CP WITH (NOLOCK) ON CM.CandidateID = CP.CandidateID										
											WHERE CP.PortalNameID = @CandidateFlagStatus
										END
									ELSE
										BEGIN 
											INSERT #candidate
											SELECT DISTINCT CM.CandidateID
												FROM [CandidateMaster] CM WITH (NOLOCK) 
												LEFT OUTER JOIN [CandidatePortal] CP WITH (NOLOCK) ON CM.CandidateID = CP.CandidateID										
											WHERE CP.PortalNameID = @CandidateFlagStatus AND 
												    CONTAINS((Email,FirstName,LastName,Home,Fax,Mobile,Work,WorkExt), @SearchString)
										END
								END
						ELSE
								BEGIN
									If @CandidateFlagStatus <> 15
										BEGIN
											INSERT #candidate
											SELECT DISTINCT CM.CandidateID
											FROM [CandidateMaster] CM WITH (NOLOCK)
											LEFT JOIN  CandidateFlag CF WITH (NOLOCK) ON CF.CandidateID = CM.CandidateID
											--LEFT JOIN FlagMaster FM WITH (NOLOCK) ON FM.FlagID = CF.FlagID
											WHERE CONTAINS (
													CM.Email
													,@SearchString
													)
												AND ( (( @CandidateFlagStatus is null or @CandidateFlagStatus = 0)and 1=1)
														OR 
														((@CandidateFlagStatus is not null and @CandidateFlagStatus <> 0) and 
																				CF.FlagID = @CandidateFlagStatus)
													)
												  AND CM.CandidateID NOT IN (SELECT CandidateID FROM CandidateFlag WITH (NOLOCK)  WHERE FlagID IN (8,11,14,12))
										END
									ELSE
										BEGIN
											IF (@SearchString IS NULL OR @SearchString = '' OR @SearchString = '""')
												BEGIN
													INSERT #candidate
													SELECT DISTINCT CM.CandidateID
													FROM [CandidateMaster] CM WITH (NOLOCK) WHERE IsRAR = @IsRAR
													 AND CM.CandidateID NOT IN (SELECT CandidateID FROM CandidateFlag WITH (NOLOCK)  WHERE FlagID IN (8,11,14,12))
												END
											ELSE
												BEGIN 
													INSERT #candidate
													SELECT DISTINCT CM.CandidateID
														FROM [CandidateMaster] CM WITH (NOLOCK) WHERE IsRAR = @IsRAR AND
																		CONTAINS ((CM.Email)
																						,@SearchString )
													    AND CM.CandidateID NOT IN (SELECT CandidateID FROM CandidateFlag WITH (NOLOCK)  WHERE FlagID IN (8,11,14,12))
												END
										END					 
								END
					END

					--For Not Hire able/Black listed or Unsubscribe
					IF @CandidateFlagStatus = 8 OR @CandidateFlagStatus = 11 OR @CandidateFlagStatus = 14
						BEGIN
							INSERT #candidate
							SELECT DISTINCT CM.CandidateID
							FROM [CandidateMaster] CM WITH (NOLOCK)					
							WHERE CONTAINS (
									CM.Email
									,@SearchString
									)
								  AND CM.CandidateID IN (SELECT CandidateID FROM CandidateFlag WITH (NOLOCK)  WHERE FlagID = @CandidateFlagStatus)
						END
				    ELSE IF @CandidateFlagStatus = 12
					   BEGIN
						  	INSERT #candidate
							SELECT DISTINCT CM.CandidateID
							FROM [CandidateMaster] CM WITH (NOLOCK)	
								INNER JOIN CandidatePortal CP WITH (NOLOCK)	
									   ON CM.CandidateID = CP.CandidateID				
							WHERE cp.PortalNameID = 19 AND 
								    ((@SearchString IS NOT NULL AND @SearchString <> '""' AND @SearchString <> ''
									   and 
								    CONTAINS (
									CM.Email
									,@SearchString
									) )
									OR 
									(@SearchString IS NULL OR @SearchString = '""' OR @SearchString = '') AND 1=1)
					   END 


				END

			IF @FilterBy = 2 --Only Attachment
				BEGIN
					IF @CandidateFlagStatus = 10 -- specific condition for 'ALL flag' which includes all flags except 'Blacklist'.
						BEGIN
							PRINT 'only attachment'

							INSERT #candidate
							SELECT DISTINCT CM.CandidateID
							FROM [CandidateMaster] CM WITH (NOLOCK)
							LEFT JOIN CandidateResume CR WITH (NOLOCK) ON CR.CandidateID = CM.CandidateID
							--INNER JOIN CandidateFlag CF WITH (NOLOCK) ON CF.CandidateID = CM.CandidateID
							--INNER JOIN FlagMaster FM WITH (NOLOCK) ON FM.FlagID = CF.FlagID
							WHERE CONTAINS (
									CR.ResumeContent
									,@SearchString
									)
								  AND CM.CandidateID NOT IN (SELECT CandidateID FROM CandidateFlag WITH (NOLOCK) WHERE FlagID IN (8,11,14,12))
								--AND CF.FlagID <> 8
					 
						END
					ELSE
						BEGIN
							PRINT 'only attachment else'
							IF @IsVeteran = 1
								BEGIN					
									IF @CandidateFlagStatus = 16 
										BEGIN 
											SET @CandidateFlagStatus = 12
										END				
									ELSE
										BEGIN
											SET @CandidateFlagStatus = 11
										END								
									IF (@SearchString IS NULL OR @SearchString = '' OR @SearchString = '')
										BEGIN
											INSERT #candidate
											SELECT DISTINCT CM.CandidateID
												FROM [CandidateMaster] CM WITH (NOLOCK) 
												LEFT OUTER JOIN [CandidatePortal] CP WITH (NOLOCK) ON CM.CandidateID = CP.CandidateID										
											WHERE CP.PortalNameID = @CandidateFlagStatus
										END
									ELSE
										BEGIN 
											INSERT #candidate
											SELECT DISTINCT CM.CandidateID
												FROM [CandidateMaster] CM WITH (NOLOCK) 
												LEFT OUTER JOIN [CandidatePortal] CP WITH (NOLOCK) ON CM.CandidateID = CP.CandidateID										
											WHERE CP.PortalNameID = @CandidateFlagStatus AND CONTAINS((Email,FirstName,LastName,Home,Fax,Mobile,Work,WorkExt), @SearchString)
										END
								END
							ELSE
								BEGIN
									If @CandidateFlagStatus <> 15
										BEGIN
											INSERT #candidate
											SELECT DISTINCT CM.CandidateID
											FROM [CandidateMaster] CM WITH (NOLOCK)
											LEFT JOIN CandidateResume CR WITH (NOLOCK) ON CR.CandidateID = CM.CandidateID
											LEFT JOIN  CandidateFlag CF WITH (NOLOCK) ON CF.CandidateID = CM.CandidateID
											--LEFT JOIN  FlagMaster FM WITH (NOLOCK) ON FM.FlagID = CF.FlagID
											WHERE CONTAINS (
													CR.ResumeContent
													,@SearchString
													)
												AND ( (( @CandidateFlagStatus is null or @CandidateFlagStatus = 0 )and 1=1)
														OR 
														((@CandidateFlagStatus is not null and @CandidateFlagStatus <> 0) and 
																				CF.FlagID = @CandidateFlagStatus)
													)
												  AND CM.CandidateID NOT IN (SELECT CandidateID FROM CandidateFlag WITH (NOLOCK)  WHERE FlagID IN (8,11,14,12))
										END
									ELSE
										BEGIN
											IF (@SearchString IS NULL OR @SearchString = '' OR @SearchString = '""')
												BEGIN
													INSERT #candidate
													SELECT DISTINCT CM.CandidateID
													FROM [CandidateMaster] CM WITH (NOLOCK) WHERE IsRAR = @IsRAR
	   												  AND CM.CandidateID NOT IN (SELECT CandidateID FROM CandidateFlag WITH (NOLOCK)  WHERE FlagID IN (8,11,14,12))
												END
											ELSE
												BEGIN 
													INSERT #candidate
													SELECT DISTINCT CM.CandidateID
														FROM [CandidateMaster] CM WITH (NOLOCK) WHERE IsRAR = @IsRAR AND
																		CONTAINS ((CM.Email)
																						,@SearchString )
		  												  AND CM.CandidateID NOT IN (SELECT CandidateID FROM CandidateFlag WITH (NOLOCK)  WHERE FlagID IN (8,11,14,12))
												END
										END
								END					 
						END

						--For Not Hire able/Black listed or Unsubscribe
						IF @CandidateFlagStatus = 8 OR @CandidateFlagStatus = 11  OR @CandidateFlagStatus = 14
							BEGIN
								INSERT #candidate
								SELECT DISTINCT CM.CandidateID
								FROM [CandidateMaster] CM WITH (NOLOCK)
								LEFT JOIN CandidateResume CR WITH (NOLOCK) ON CR.CandidateID = CM.CandidateID					
								WHERE CONTAINS (
										CR.ResumeContent
										,@SearchString
										)
									  AND CM.CandidateID IN (SELECT CandidateID FROM CandidateFlag WITH(NOLOCK) WHERE FlagID = @CandidateFlagStatus)
							END
						  ELSE IF @CandidateFlagStatus = 12
							 BEGIN
						  		  INSERT #candidate
								  SELECT DISTINCT
											CM.CandidateID
									   FROM [CandidateMaster] CM WITH (NOLOCK)
										   INNER JOIN CandidatePortal CP WITH (NOLOCK) ON CM.CandidateID = CP.CandidateID
										   LEFT JOIN CandidateResume CR WITH (NOLOCK) ON CR.CandidateID = CM.CandidateID
									   WHERE cp.PortalNameID = 19
										    AND ((@SearchString IS NOT NULL
												AND @SearchString <> '""'
												AND @SearchString <> ''
												AND CONTAINS(CR.ResumeContent, @SearchString))
											    OR (@SearchString IS NULL
												   OR @SearchString = '""'
												   OR @SearchString = '')
											    AND 1 = 1)
							 END 
				END

			IF @FilterBy = 3 --Only HTML Resume
				BEGIN
					IF @CandidateFlagStatus = 10 -- specific condition for 'ALL flag' which includes all flags except 'Blacklist'.
						BEGIN
							PRINT 'only html resume all'

							INSERT #candidate
							SELECT CM.CandidateID
							FROM [CandidateMaster] CM WITH (NOLOCK)
							LEFT JOIN DisplayCandidateResume DCR WITH (NOLOCK) ON DCR.CandidateID = CM.CandidateID
							--INNER JOIN CandidateFlag CF WITH (NOLOCK) ON CF.CandidateID = CM.CandidateID
							--INNER JOIN FlagMaster FM WITH (NOLOCK) ON FM.FlagID = CF.FlagID
							WHERE CONTAINS (
									DCR.HTMLResumeContent
									,@SearchString
									)
								--AND CF.FlagID IN (1,2,3,4,5,6,7,9,12,13,8,11)
								AND NOT EXISTS (
									SELECT tt.CandidateID
									FROM #candidate tt
									WHERE tt.CandidateID = cm.CandidateID
									)
								 AND CM.CandidateID NOT IN (SELECT CandidateID FROM CandidateFlag WITH(NOLOCK) WHERE FlagID IN (8,11,14,12))
						 
						END
					ELSE
						BEGIN
							PRINT 'only html resume all else'
							IF @IsVeteran = 1
								BEGIN					
									IF @CandidateFlagStatus = 16 
										BEGIN 
											SET @CandidateFlagStatus = 12
										END				
									ELSE
										BEGIN
											SET @CandidateFlagStatus = 11
										END								
									IF (@SearchString IS NULL OR @SearchString = '')
										BEGIN											
											INSERT #candidate
											SELECT DISTINCT CM.CandidateID
												FROM [CandidateMaster] CM WITH (NOLOCK) 
												LEFT OUTER JOIN [CandidatePortal] CP WITH (NOLOCK) ON CM.CandidateID = CP.CandidateID										
											WHERE CP.PortalNameID = @CandidateFlagStatus

										END
									ELSE
										BEGIN 
											INSERT #candidate
											SELECT DISTINCT CM.CandidateID
												FROM [CandidateMaster] CM WITH (NOLOCK) 
												LEFT OUTER JOIN [CandidatePortal] CP WITH (NOLOCK) ON CM.CandidateID = CP.CandidateID	
												LEFT OUTER JOIN DisplayCandidateResume DCR WITH (NOLOCK) ON DCR.CandidateID = CM.CandidateID	
												LEFT OUTER JOIN CandidateResume CR  WITH (NOLOCK) ON CR.CandidateID = CM.CandidateID
												LEFT OUTER JOIN ResumeSkills RS WITH (NOLOCK) ON RS.ResumeID = CR.ResumeID
												LEFT OUTER JOIN SkillDetail SD WITH (NOLOCK) ON RS.SkillsID = SD.SkillsID
												LEFT OUTER JOIN SkillMaster SM WITH (NOLOCK) ON SD.SkillID = SM.SkillID								
											WHERE CP.PortalNameID = @CandidateFlagStatus  
											AND (CONTAINS ( DCR.HTMLResumeContent ,@SearchString)
											  OR (CONTAINS(SM.SkillName, @SearchString))
											  OR CONTAINS((Email,FirstName,LastName,Home,Fax,Mobile,Work,WorkExt), @SearchString)		   
													   )
										 
										END
								END
							ELSE
								BEGIN
									If @CandidateFlagStatus <> 15
										BEGIN
											INSERT #candidate
											SELECT DISTINCT CM.CandidateID
											FROM [CandidateMaster] CM WITH (NOLOCK)
											LEFT JOIN DisplayCandidateResume DCR WITH (NOLOCK) ON DCR.CandidateID = CM.CandidateID
											LEFT JOIN  CandidateFlag CF WITH (NOLOCK) ON CF.CandidateID = CM.CandidateID
											--LEFT JOIN FlagMaster FM WITH (NOLOCK) ON FM.FlagID = CF.FlagID
											WHERE CONTAINS (DCR.HTMLResumeContent,@SearchString)
												AND 
												( (( @CandidateFlagStatus is null or @CandidateFlagStatus = 0 )and 1=1)
													OR 
													((@CandidateFlagStatus is not null and @CandidateFlagStatus <> 0) and 
																			CF.FlagID = @CandidateFlagStatus)
												)
											 AND CM.CandidateID NOT IN (SELECT CandidateID FROM CandidateFlag WITH(NOLOCK) WHERE FlagID IN (8,11,14,12))

										END
									ELSE
										BEGIN
											IF (@SearchString IS NULL OR @SearchString = '' OR @SearchString = '""')
												BEGIN
													INSERT #candidate
													SELECT DISTINCT CM.CandidateID
													FROM [CandidateMaster] CM WITH (NOLOCK) WHERE IsRAR = @IsRAR
			 											 AND CM.CandidateID NOT IN (SELECT CandidateID FROM CandidateFlag WITH(NOLOCK) WHERE FlagID IN (8,11,14,12))
													   
												END
											ELSE
												BEGIN 
													INSERT #candidate
													SELECT DISTINCT CM.CandidateID
													FROM [CandidateMaster] CM WITH (NOLOCK) WHERE IsRAR = @IsRAR AND
														CONTAINS ((CM.Email),@SearchString )
															 AND CM.CandidateID NOT IN (SELECT CandidateID FROM CandidateFlag WITH(NOLOCK) WHERE FlagID IN (8,11,14,12))
			
												END
										END
								END							 
						END
					
						--For Not Hire able/Black listed or Unsubscribe
						IF @CandidateFlagStatus = 8 OR @CandidateFlagStatus = 11 OR @CandidateFlagStatus = 14
						    BEGIN
							    INSERT #candidate
							    SELECT DISTINCT CM.CandidateID
							    FROM [CandidateMaster] CM WITH (NOLOCK)
							    LEFT JOIN DisplayCandidateResume DCR WITH (NOLOCK) ON DCR.CandidateID = CM.CandidateID					
							    WHERE CONTAINS (
									    DCR.HTMLResumeContent
									    ,@SearchString
									    )
									 AND CM.CandidateID IN (SELECT CandidateID FROM CandidateFlag WITH(NOLOCK) WHERE FlagID = @CandidateFlagStatus)
						    END	
						ELSE IF @CandidateFlagStatus = 12
						  BEGIN
						  		INSERT #candidate
								SELECT DISTINCT CM.CandidateID
								FROM [CandidateMaster] CM WITH (NOLOCK)	
								    INNER JOIN CandidatePortal CP WITH (NOLOCK)	
										  ON CM.CandidateID = CP.CandidateID				
								    LEFT JOIN DisplayCandidateResume DCR WITH (NOLOCK) ON DCR.CandidateID = CM.CandidateID
								WHERE cp.PortalNameID = 19 AND 
									   ((@SearchString IS NOT NULL AND @SearchString <> '""' AND @SearchString <> ''
										  and CONTAINS (DCR.HTMLResumeContent,@SearchString) )
										  OR 
										  (@SearchString IS NULL OR @SearchString = '""' OR @SearchString = '') AND 1=1)
						  END 									
				END

			IF @FilterBy = 0
			BEGIN
			
			--PRINT 'FITER 0'

			IF @CandidateFlagStatus = 8 OR @CandidateFlagStatus = 11 OR @CandidateFlagStatus = 14
				BEGIN
					   IF (@SearchString IS NULL OR @SearchString = '' OR @SearchString = '""')
							BEGIN
								INSERT #candidate
										SELECT DISTINCT CM.CandidateID
										FROM [CandidateMaster] CM WITH (NOLOCK)
										INNER JOIN CandidateFlag CF WITH (NOLOCK) ON CF.CandidateID = CM.CandidateID									
										WHERE CM.CandidateID IN (SELECT CandidateID FROM CandidateFlag WITH(NOLOCK) WHERE FlagID = @CandidateFlagStatus) 
							END
						ELSE
							BEGIN
								INSERT #candidate
									SELECT DISTINCT CM.CandidateID
									FROM [CandidateMaster] CM WITH (NOLOCK)
									LEFT JOIN CandidateResume CR WITH (NOLOCK) ON CR.CandidateID = CM.CandidateID
									INNER JOIN CandidateFlag CF WITH (NOLOCK) ON CF.CandidateID = CM.CandidateID								
									WHERE CONTAINS (
											CR.ResumeContent
													,@SearchString
													)									
										   AND CM.CandidateID IN (SELECT CandidateID FROM CandidateFlag WITH(NOLOCK) WHERE FlagID = @CandidateFlagStatus)
									UNION
								
									SELECT DISTINCT CM.CandidateID
									FROM [CandidateMaster] CM WITH (NOLOCK)
									LEFT JOIN CandidateResume CR WITH (NOLOCK) ON CR.CandidateID = CM.CandidateID
									LEFT JOIN  CandidateFlag CF WITH (NOLOCK) ON CF.CandidateID = CM.CandidateID								
									WHERE CONTAINS ((CM.FirstName, CM.LastName, CM.Mobile, CM.Home, CM.Work, CM.Email),@SearchString ) 									
										AND CM.CandidateID IN (SELECT CandidateID FROM CandidateFlag WITH(NOLOCK) WHERE FlagID = @CandidateFlagStatus)
							END
				END
			ELSE IF @CandidateFlagStatus = 12
				BEGIN
					   INSERT #candidate
					   SELECT DISTINCT CM.CandidateID
					   FROM [CandidateMaster] CM WITH (NOLOCK)	
						  INNER JOIN CandidatePortal CP WITH (NOLOCK)	
								ON CM.CandidateID = CP.CandidateID				
					   WHERE cp.PortalNameID = 19 AND 
							 ((@SearchString IS NOT NULL AND @SearchString <> '""' AND @SearchString <> ''
								and 
								CONTAINS ((CM.FirstName, CM.LastName, CM.Mobile, CM.Home, CM.Work, CM.Email),@SearchString )  )
								OR 
								(@SearchString IS NULL OR @SearchString = '""' OR @SearchString = '') AND 1=1)
				END
			ELSE	IF @CandidateFlagStatus <> 10
				BEGIN
						IF (@SearchString IS NOT NULL AND @SearchString <> '' AND @SearchString <> '""')
							BEGIN
								INSERT #candidate								
									SELECT DISTINCT CM.CandidateID
									FROM [CandidateMaster] CM WITH (NOLOCK)
									LEFT JOIN CandidateResume CR WITH (NOLOCK) ON CR.CandidateID = CM.CandidateID
									LEFT JOIN  CandidateFlag CF WITH (NOLOCK) ON CF.CandidateID = CM.CandidateID								
									WHERE CONTAINS (
											CR.ResumeContent
										,@SearchString
										)
										AND ( (( @CandidateFlagStatus IS NULL OR @CandidateFlagStatus = 0 )and 1=1)
											OR 
											((@CandidateFlagStatus IS NOT NULL AND @CandidateFlagStatus <> 0) and 
																	CF.FlagID = @CandidateFlagStatus)
											)
										AND CM.CandidateID NOT IN (SELECT CandidateID FROM CandidateFlag WITH(NOLOCK) WHERE FlagID IN (8,11,14,12))
								UNION	 								
									SELECT DISTINCT CM.CandidateID
									FROM [CandidateMaster] CM WITH (NOLOCK)
									LEFT JOIN CandidateResume CR WITH (NOLOCK) ON CR.CandidateID = CM.CandidateID
									LEFT JOIN  CandidateFlag CF WITH (NOLOCK) ON CF.CandidateID = CM.CandidateID								
									WHERE  CONTAINS (
											(CM.FirstName, CM.LastName, CM.Mobile, CM.Home, CM.Work, CM.Email)
													,@SearchString ) 
										AND ( (( @CandidateFlagStatus is null or  @CandidateFlagStatus = 0 )and 1=1)
												OR 
												((@CandidateFlagStatus is not null and @CandidateFlagStatus <> 0) and 
																		CF.FlagID = @CandidateFlagStatus)
											)
										AND CM.CandidateID NOT IN (SELECT CandidateID FROM CandidateFlag WITH(NOLOCK) WHERE FlagID IN (8,11,14,12))
							END
				END


				IF @CandidateFlagStatus = 10 -- specific condition for 'ALL flag' which includes all flags except 'Blacklist'.
					BEGIN
						IF (@SearchString IS NULL OR @SearchString = '' OR @SearchString = '""')
							BEGIN
								--PRINT 'all fileter 0'

								INSERT #candidate
								SELECT DISTINCT CM.CandidateID
								FROM [CandidateMaster] CM WITH (NOLOCK)
								INNER JOIN CandidateFlag CF WITH (NOLOCK) ON CF.CandidateID = CM.CandidateID
								--INNER JOIN FlagMaster FM WITH (NOLOCK) ON FM.FlagID = CF.FlagID
								--WHERE CF.FlagID IN (1,2,3,4,5,6,7,9,12,13,8,11)
								WHERE CM.CandidateID NOT IN (SELECT CandidateID FROM CandidateFlag WITH(NOLOCK) WHERE FlagID IN (8,11,14,12)) 
							END
						ELSE
							BEGIN
								INSERT #candidate
								SELECT DISTINCT CM.CandidateID
								FROM [CandidateMaster] CM WITH (NOLOCK)
								LEFT JOIN CandidateResume CR WITH (NOLOCK) ON CR.CandidateID = CM.CandidateID
								INNER JOIN CandidateFlag CF WITH (NOLOCK) ON CF.CandidateID = CM.CandidateID
								--INNER JOIN FlagMaster FM WITH (NOLOCK) ON FM.FlagID = CF.FlagID
								WHERE CONTAINS (
										CR.ResumeContent
												,@SearchString
												)
									--AND CF.FlagID    IN  (1,2,3,4,5,6,7,9,12,13,8,11)
									   AND CM.CandidateID NOT IN (SELECT CandidateID FROM CandidateFlag WITH(NOLOCK) WHERE FlagID IN (8,11,14,12))
								UNION
								
								SELECT DISTINCT CM.CandidateID
								FROM [CandidateMaster] CM WITH (NOLOCK)
								LEFT JOIN CandidateResume CR WITH (NOLOCK) ON CR.CandidateID = CM.CandidateID
								LEFT JOIN  CandidateFlag CF WITH (NOLOCK) ON CF.CandidateID = CM.CandidateID
								--LEFT JOIN  FlagMaster FM WITH (NOLOCK) ON FM.FlagID = CF.FlagID
								WHERE CONTAINS (
										(CM.FirstName, CM.LastName, CM.Mobile, CM.Home, CM.Work, CM.Email)
												,@SearchString ) 
									--AND CF.FlagID   IN  (1,2,3,4,5,6,7,9,12,13,8,11)
									AND CM.CandidateID NOT IN (SELECT CandidateID FROM CandidateFlag WITH(NOLOCK) WHERE FlagID IN (8,11,14,12))
							END
					END
				ELSE
					BEGIN

						IF (@SearchString IS NOT NULL AND @SearchString <> '' AND @SearchString <> '""')
							BEGIN
								--PRINT 'all fileter rest of all'
								IF @IsVeteran = 1
									BEGIN	
									    IF @CandidateFlagStatus = 16 
										  BEGIN 
											 SET @CandidateFlagStatus = 12
										  END				
									    IF @CandidateFlagStatus = 17 
										  BEGIN 
											 SET @CandidateFlagStatus = 11
										  END	
																																		
										IF (@SearchString IS NULL OR @SearchString = '' OR @SearchString = '""')
											BEGIN
												
												INSERT #candidate
												SELECT DISTINCT CM.CandidateID
													FROM [CandidateMaster] CM WITH (NOLOCK) 
													LEFT OUTER JOIN [CandidatePortal] CP WITH (NOLOCK) ON CM.CandidateID = CP.CandidateID										
												WHERE CP.PortalNameID = @CandidateFlagStatus
											END
										ELSE
											BEGIN 
												INSERT #candidate
												SELECT DISTINCT CM.CandidateID
													FROM vw_CandidateBasicSearch CM WITH (NOLOCK) 
													LEFT OUTER JOIN [CandidatePortal] CP WITH (NOLOCK) ON CM.CandidateID = CP.CandidateID										
													LEFT OUTER JOIN CandidateResume CR  WITH (NOLOCK) ON CR.CandidateID = CM.CandidateID
													LEFT OUTER JOIN ResumeSkills RS WITH (NOLOCK) ON RS.ResumeID = CR.ResumeID
													LEFT OUTER JOIN SkillDetail SD WITH (NOLOCK) ON RS.SkillsID = SD.SkillsID
													LEFT OUTER JOIN SkillMaster SM WITH (NOLOCK) ON SD.SkillID = SM.SkillID
												WHERE CP.PortalNameID = @CandidateFlagStatus AND 
												    (CONTAINS ((CM.Email),@SearchString )
													   OR (CONTAINS(SM.SkillName, @SearchString))
													   OR CONTAINS((Email,CandidateName,Home,Fax,Mobile,Work,WorkExt), @SearchString)
													   )

											END
									END
							ELSE
								BEGIN
									IF @CandidateFlagStatus <> 15
										BEGIN
											INSERT #candidate
								
											SELECT DISTINCT CM.CandidateID
											FROM [CandidateMaster] CM WITH (NOLOCK)
											LEFT JOIN CandidateResume CR WITH (NOLOCK) ON CR.CandidateID = CM.CandidateID
											LEFT JOIN  CandidateFlag CF WITH (NOLOCK) ON CF.CandidateID = CM.CandidateID
											--LEFT JOIN  FlagMaster FM WITH (NOLOCK) ON FM.FlagID = CF.FlagID
											WHERE CONTAINS (
													CR.ResumeContent
												,@SearchString
												)
												AND ( (( @CandidateFlagStatus is null or @CandidateFlagStatus = 0 )and 1=1)
													OR 
													((@CandidateFlagStatus is not null and @CandidateFlagStatus <> 0) and 
																			CF.FlagID = @CandidateFlagStatus)
													)
												AND CM.CandidateID NOT IN (SELECT CandidateID FROM CandidateFlag WITH(NOLOCK) WHERE FlagID IN (8,11,14,12))
											UNION	 
								
											SELECT DISTINCT CM.CandidateID
											FROM vw_CandidateBasicSearch CM WITH (NOLOCK)
											LEFT JOIN CandidateResume CR WITH (NOLOCK) ON CR.CandidateID = CM.CandidateID
											LEFT JOIN  CandidateFlag CF WITH (NOLOCK) ON CF.CandidateID = CM.CandidateID
											--LEFT JOIN  FlagMaster FM WITH (NOLOCK) ON FM.FlagID = CF.FlagID
											WHERE  CONTAINS (
													(CM.CandidateName, CM.Mobile, CM.Home, CM.Work, CM.Email)
															,@SearchString ) 
												AND ( (( @CandidateFlagStatus is null or  @CandidateFlagStatus = 0 )and 1=1)
														OR 
														((@CandidateFlagStatus is not null and @CandidateFlagStatus <> 0) and 
																				CF.FlagID = @CandidateFlagStatus)
													)
												AND CM.CandidateID NOT IN (SELECT CandidateID FROM CandidateFlag WITH(NOLOCK) WHERE FlagID IN (8,11,14,12))	
										END
									ELSE
										BEGIN
											INSERT #candidate
											SELECT DISTINCT CM.CandidateID
											FROM [CandidateMaster] CM WITH (NOLOCK) WHERE IsRAR = @IsRAR AND
											CONTAINS ((CM.FirstName, CM.LastName, CM.Mobile, CM.Home, CM.Work, CM.Email)
												,@SearchString )
												AND CM.CandidateID NOT IN (SELECT CandidateID FROM CandidateFlag WITH(NOLOCK) WHERE FlagID IN (8,11,14,12))	
										END	
									END							
								END
						ELSE
							BEGIN
								IF @IsVeteran = 1
									BEGIN															
										IF (@SearchString IS NULL OR @SearchString = '' OR @SearchString = '""')
											BEGIN
												IF @CandidateFlagStatus = 16 
													BEGIN 
														SET @CandidateFlagStatus = 12
													END				
												ELSE
													BEGIN
														SET @CandidateFlagStatus = 11
													END

												INSERT #candidate
												SELECT DISTINCT CM.CandidateID
													FROM [CandidateMaster] CM WITH (NOLOCK) 
													LEFT OUTER JOIN [CandidatePortal] CP WITH (NOLOCK) ON CM.CandidateID = CP.CandidateID										
												WHERE CP.PortalNameID = @CandidateFlagStatus
											END
										ELSE
											BEGIN 
												INSERT #candidate
												SELECT DISTINCT CM.CandidateID
													FROM vw_CandidateBasicSearch CM WITH (NOLOCK) 
													LEFT OUTER JOIN [CandidatePortal] CP WITH (NOLOCK) ON CM.CandidateID = CP.CandidateID										
													LEFT OUTER JOIN CandidateResume CR  WITH (NOLOCK) ON CR.CandidateID = CM.CandidateID
													LEFT OUTER JOIN ResumeSkills RS WITH (NOLOCK) ON RS.ResumeID = CR.ResumeID
													LEFT OUTER JOIN SkillDetail SD WITH (NOLOCK) ON RS.SkillsID = SD.SkillsID
													LEFT OUTER JOIN SkillMaster SM WITH (NOLOCK) ON SD.SkillID = SM.SkillID
												WHERE CP.PortalNameID = @CandidateFlagStatus AND 
												    (CONTAINS ((CM.Email),@SearchString )
													   OR (CONTAINS(SM.SkillName, @SearchString))
													   OR CONTAINS((Email,CandidateName,Home,Fax,Mobile,Work,WorkExt), @SearchString)
													   )

											END
									END
								ELSE
									BEGIN
										IF @CandidateFlagStatus <> 15
										   BEGIN
											   INSERT #candidate
											   SELECT DISTINCT CM.CandidateID
											   FROM [CandidateMaster] CM WITH (NOLOCK)
											   LEFT JOIN  CandidateFlag CF WITH (NOLOCK) ON CF.CandidateID = CM.CandidateID
											   --LEFT JOIN  FlagMaster FM WITH (NOLOCK) ON FM.FlagID = CF.FlagID
											   WHERE   ( (( @CandidateFlagStatus is null or @CandidateFlagStatus = 0 )and 1=1)
												   OR 
												   ((@CandidateFlagStatus is not null and   @CandidateFlagStatus <> 0) and 
																		   CF.FlagID = @CandidateFlagStatus)
												   )
												   AND CM.CandidateID NOT IN (SELECT CandidateID FROM CandidateFlag WITH(NOLOCK) WHERE FlagID IN (8,11,14,12))
										   END
									   ELSE
										   BEGIN
											   INSERT #candidate
											   SELECT DISTINCT CM.CandidateID
											   FROM [CandidateMaster] CM WITH (NOLOCK) WHERE IsRAR = @IsRAR
												   AND CM.CandidateID NOT IN (SELECT CandidateID FROM CandidateFlag WITH(NOLOCK) WHERE FlagID IN (8,11,14,12))
										   END
									END
							END
				END
				
			END

			--select COUNT(1) from #candidate 
			;WITH CandidateIDs  AS 
			(
				select ROW_NUMBER() OVER(PARTITION BY CANDIDATEID ORDER BY CANDIDATEID) RN, CANDIDATEID from #candidate 
			)
			SELECT CM.CandidateID
				,ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),EMAIL)AS CandidateName
				,isnull(CityM.CityName, '') + ',' + isnull(SM.StateShortName, '') + ',' + isnull(ZM.ZIPCode, '') AS CandidateAddress
				,CM.Email
				,Home = CASE WHEN CM.Home IS NOT NULL AND @CandidateFlagStatus IN (8,11,14) THEN STUFF(CM.Home,1,6,'XXX-XXX-') ELSE CM.Home END 
				,CM.Fax
				,Mobile = CASE WHEN CM.Mobile IS NOT NULL AND @CandidateFlagStatus IN (8,11,14) THEN STUFF(CM.Mobile,1,6,'XXX-XXX-') ELSE CM.Mobile END 
				,Work = CASE WHEN CM.Work IS NOT NULL AND @CandidateFlagStatus IN (8,11,14) THEN STUFF(CM.Work,1,6,'XXX-XXX-') ELSE CM.Work END 
				,CM.WorkExt
				,CM.CreatedDate
				,STUFF((
						SELECT ', ' + sm.SkillName
						FROM SkillMaster SM WITH (NOLOCK)
						INNER JOIN SkillDetail SD WITH (NOLOCK) ON SD.SkillID = SM.SkillID
						INNER JOIN ResumeSkills RS WITH (NOLOCK) ON RS.SkillsID = SD.SkillsID
						INNER JOIN CandidateResume CR WITH (NOLOCK) ON CR.ResumeID = RS.ResumeID
						WHERE CR.CandidateID = Cm.CandidateID
						--And Not exists(Select 1 from #HiredCandidate hc Where hc.CandidateID = CM.CandidateID)		
						FOR XML Path('')
						), 1, 1, '') AS CandidateSkills
				,cand.SubmissionHistory
				,(COUNT(1) OVER ()) AS TotalCount
				,IsHotListed = CASE WHEN (FLAGS.hotlisted>= 1)
										THEN 1 ELSE 0 END
				,IsDNC = CASE WHEN (FLAGS.DNC>= 1)
										THEN 1 ELSE 0 END
				,CM.VerifiedByEmail --------------•	For Task:   Task 1462:Highlight Invalid Emails
				,CandidateFlagStatus = @CandidateFlagStatus
				,PreferredCity = STUFF((SELECT ', ' + RCityM.CityName FROM CandidateRelocation CRL 
												LEFT JOIN CityMaster RCityM WITH (NOLOCK) ON RCityM.CityID = CRL.CityID
												WHERE CRL.CandidateID = tt.CandidateID
												FOR XML PATH ('')),1,2,'')
				,PreferredState = STUFF((SELECT ', ' + RSM.StateName FROM CandidateRelocation CRL 
												LEFT JOIN StateMaster RSM WITH (NOLOCK) ON  RSM.StateID = CRL.StateID 
												WHERE CRL.CandidateID = tt.CandidateID
												FOR XML PATH ('')),1,2,'')
				,cm.ProfileUpdatedOn AS ProfileupdatedDate
			FROM CandidateIDs tt
			INNER JOIN CandidateMaster CM WITH (NOLOCK) ON tt.CandidateID = cm.CandidateID
			Left JOIN CandidateResume CR WITH (NOLOCK) ON CR.CandidateID = CM.CandidateID
			Left JOIN candidateCONtacttxn CCT WITH (NOLOCK) ON CM.CandidateID = CCT.candidateID
			Left JOIN AddressMaster AM WITH (NOLOCK) ON AM.addressID = CCT.addressID
			Left JOIN Zipcodemaster ZM WITH (NOLOCK) ON AM.ZipCodeID = ZM.zipcodeID
			Left JOIN CityMaster CityM WITH (NOLOCK) ON CityM.CityID = ZM.CityID
			Left JOIN StateMaster SM WITH (NOLOCK) ON SM.StateID = CityM.StateID
			LEFT OUTER JOIN (
				SELECT s.CandidateID
					,COUNT(1) AS SubmissionHistory
				FROM Selection S WITH (NOLOCK)
				INNER JOIN MultipleSelection MS WITH (NOLOCK) ON s.SelectionID = MS.SelectionID
				WHERE ms.ActionTaken >= 3
				GROUP BY s.CandidateID
				) AS cand ON cand.CandidateID = CM.CandidateID
			LEFT OUTER JOIN (SELECT CandidateID
								,Sum(case when cfg.Flagid=5 then 1 else 0 end) hotlisted
								,Sum(case when cfg.Flagid=14 then  1 else 0 end) DNC
								 FROM CandidateFlag cfg WITH (NOLOCK)
                                      WHERE  cfg.FlagID IN( 5,14) 
									  GROUP BY cfg.CandidateID
									  ) FLAGS on FLAGS.CandidateID=cm.CandidateID			
			WHERE tt.RN = 1
				AND ((CM.IsRAR = @IsRAR AND @IsRAR = 1) OR (@IsRAR <> 1 AND 1 = 1)) --find the candidates with TSC and other flag
				AND  NOT EXISTS ( 
					SELECT candidateid
					FROM vw_HiredCandidateList a
					WHERE a.CandidateID = tt.CandidateID
					) -------------------   Uncommented by Sandip patel on 27-06-2016 because of hired and On-boarding candidate should not be search here. 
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
						END DESC
					,CASE WHEN @OrderBy = 'ProfileUpdatedOn' and @SortBy='ASC'  THEN CM.ProfileUpdatedOn
						     END ASC
					,CASE WHEN @OrderBy = 'ProfileUpdatedOn' and @SortBy='DESC' THEN CM.ProfileUpdatedOn
						     END DESC
			OFFSET @FirstRec Rows

			FETCH NEXT @pageSize rows ONLY
			OPTION (RECOMPILE);

			 
		END
			COMMIT;
		END TRY

		BEGIN CATCH
			if (@@ERROR <> 0 )
			BEGIN
				IF @@TRANCOUNT > 0
					Rollback Transaction;
			END
			EXEC uspErrorHandling
		END CATCH;
END

GO

