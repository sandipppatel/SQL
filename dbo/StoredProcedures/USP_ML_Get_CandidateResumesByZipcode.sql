
CREATE PROCEDURE [dbo].[USP_ML_Get_CandidateResumesByZipcode] 

/*
Author		 : Sandip Patel.
Updated On	 : 07/Sep/2021
Description	 : Fecth records for Candidate Resume
Parameters	 : EXEC dbo.[USP_ML_Get_CandidateResumesByZipcode]  '34208'
Parameters	 : EXEC dbo.[USP_ML_Get_CandidateResumesByZipcode]  '12345'

-----
Changed History
SrNo.		UpdatedDate			UpdatedBy				DESC
1			17-July-2023		Sandip Patel.			Candidate Filtered by countryid. That country is in Requirement.
2			14-May-2025		    Deepali P			    Change the FlagId based on conditions for SourceAbled only. (CM.CompanyID  = 14)
3           29 May 2025         Sunil Jadhav            replace default result with 0

DECLARE 
*/
@Zipcode	   NVARCHAR(15) = N'',
@Miles         INT = 30  
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @StartLatitude FLOAT, @StartLongitude FLOAT;
             DECLARE @GEO1 GEOGRAPHY, @Str VARCHAR(4000)= '', @Jobtitle VARCHAR(1000)= '', @JobTitleID INT= 0, @IsRemoteLocation BIT= 0;
			 DECLARE @CountryID  int  = 1
			  

			 
 
				 DECLARE @CanList TAble(CandidateID INT, CountryID INT)  
				 INSERT INTO @CanList(CandidateID,CountryID) 
				 Select CM.CandidateID, CM.CountryID  From [dbo].CandidateMaster CM WITH (NOLOCK)
                              INNER JOIN [dbo].[CandidateContactTxn] CCR WITH (NOLOCK) ON CM.CandidateID = CCR.CandidateID
                              INNER JOIN AddressMaster AM WITH (NOLOCK) ON AM.AddressID = CCR.AddressID
                              INNER JOIN ZIPCodeMaster ZM WITH (NOLOCK) ON ZM.ZIPCodeID = AM.ZIPCodeID
						WHERE ZM.Zipcode = @Zipcode and CM.CompanyID  = 14
						AND CM.ProfileUpdatedOn >= DATEADD(YEAR, -2, GETDATE())  
						AND NOT EXISTS
                         (
                             SELECT 1
                             FROM CandidateFlag CF WITH (NOLOCK)
                             --WHERE CF.FlagID IN(8, 9, 11, 12)
							 WHERE CF.FlagID IN(8, 11, 14,30)
                             AND CF.CandidateID = CM.CandidateID
                         )
						 AND NOT EXISTS
							 (
								 SELECT 1
								 FROM vw_HiredCandidateList hc WITH (NOLOCK)
								 WHERE hc.CandidateID = CM.CandidateID
							 )
						AND NOT Exists(Select 1 from [dbo].[ClientHiringManagerMaster] h WITH(NOLOCK) Where h.Email  = CM.Email)
						AND NOT Exists(Select 1 from [dbo].CommunityMemberMaster CMM WITH(NOLOCK) INNER JOIN [dbo].[CommunityMemberRoleTxn] CMR WITH(NOLOCK) ON CMM.[CommunityMemberID] = CMR.[CommunityMemberID]
										Where CMM.Email  = CM.Email and CMR.[CommunityRoleID] in (3,9))

													
						  

					Select @StartLatitude = [Latitude],
							@StartLongitude = [Longitude],
							@CountryID = [CountryID]
						FROM [dbo].[vw_AddressDetail] WITH(NOLOCK) WHERE [ZIPCode] = @Zipcode

					DECLARE @IsMileSet bit  = 0 
					IF @StartLatitude IS NOT NULL
						AND @StartLongitude IS NOT NULL
					 BEGIN
						 SET @geo1 = GEOGRAPHY ::Point(@StartLatitude, @StartLongitude, 4326);
						 SET @IsMileSet  = 1;
					 END;

					 IF @CountryID is null or @CountryID = 0 
					 BEGIN
						 Select  @CountryID =  CM.CountryID  From [dbo].CountryMaster CM WITH (NOLOCK)
                              INNER JOIN [dbo].StateMaster SM WITH (NOLOCK) ON CM.CountryID = SM.CountryID
                              INNER JOIN CityMaster CT WITH (NOLOCK) ON CT.StateID = SM.StateID
                              INNER JOIN ZIPCodeMaster ZM WITH (NOLOCK) ON ZM.CityID = CT.CityID
						WHERE ZM.Zipcode = @Zipcode
							
						IF @CountryID is null or @CountryID = 0 
						 BEGIN
							 GOTO EmptyData;
						 END
					 END
					 --SELECT * FROM @CanList CF 

						--SELECT Count(1) FROM @CanList


					 IF ( SELECT Count(1) FROM @CanList CF ) BETWEEN 1 and 500
                        BEGIN
                             SELECT CandidateID,
                                    ResumeText
                                    --LastUpdate--, Miles, profiledate  
                             FROM
                             (
                                 SELECT TOP 10000 cm.CandidateID,
                                                  CR.ResumeContent AS ResumeText,
                                                  LastUpdate = (DATEDIFF(month, cm.ProfileUpdatedOn, GETDATE())),
                                                  ROUND((@geo1.STDistance(GEOGRAPHY ::Point(ISNULL(Latitude, 0), ISNULL(Longitude, 0), 4326))) / 1609.344, 2) Miles,
                                                  isnull(Cm.ModifiedDate, Cm.CreatedDate) AS profiledate
									 FROM [dbo].CandidateMaster CM WITH (NOLOCK)
									  INNER JOIN [dbo].[CandidateContactTxn] CCR WITH (NOLOCK) ON CM.CandidateID = CCR.CandidateID
									  INNER JOIN AddressMaster AM WITH (NOLOCK) ON AM.AddressID = CCR.AddressID
									  INNER JOIN ZIPCodeMaster ZM WITH (NOLOCK) ON ZM.ZIPCodeID = AM.ZIPCodeID
									  LEFT JOIN [dbo].CandidateResume CR WITH (NOLOCK) ON CR.CandidateID = CM.CandidateID
								 WHERE CR.ResumeContent is not null and CM.CompanyID  = 14
								 AND CM.CountryId = @CountryID  
								 AND CM.ProfileUpdatedOn >= DATEADD(YEAR, -2, GETDATE())  
								 AND NOT EXISTS
									 (
										 SELECT 1
										 FROM CandidateFlag CF WITH (NOLOCK)
										 --WHERE CF.FlagID IN(8, 9, 11, 12)
										 WHERE CF.FlagID IN(8, 11, 14,30)
										 AND CF.CandidateID = CM.CandidateID
									 )
								 AND NOT EXISTS
										 (
											 SELECT 1
											 FROM vw_HiredCandidateList hc WITH (NOLOCK)
											 WHERE hc.CandidateID = CM.CandidateID
										 )
								 AND NOT Exists(Select 1 from [dbo].[ClientHiringManagerMaster] h WITH(NOLOCK) Where h.Email  = CM.Email)
								 AND NOT Exists(Select 1 from [dbo].CommunityMemberMaster CMM WITH(NOLOCK) INNER JOIN [dbo].[CommunityMemberRoleTxn] CMR WITH(NOLOCK) ON CMM.[CommunityMemberID] = CMR.[CommunityMemberID]
													Where CMM.Email  = CM.Email and CMR.[CommunityRoleID] in (3,9))

                             ) x
                             ORDER BY Miles ASC,
                                      profiledate DESC;
                         END;
					 ELSE IF ( SELECT Count(1) FROM @CanList CF ) > 500
                        BEGIN

                             SELECT CandidateID,
                                    ResumeText
                                    --LastUpdate--, Miles, profiledate  
                             FROM
                             (
                                 SELECT TOP 10000 cm.CandidateID,
                                                  CR.ResumeContent AS ResumeText,
                                                  LastUpdate = (DATEDIFF(month, cm.ProfileUpdatedOn, GETDATE())),
                                                  ROUND((@geo1.STDistance(GEOGRAPHY ::Point(ISNULL(Latitude, 0), ISNULL(Longitude, 0), 4326))) / 1609.344, 2) Miles,
                                                  isnull(Cm.ModifiedDate, Cm.CreatedDate) AS profiledate
									 FROM [dbo].CandidateMaster CM WITH (NOLOCK)
									  INNER JOIN [dbo].[CandidateContactTxn] CCR WITH (NOLOCK) ON CM.CandidateID = CCR.CandidateID
									  INNER JOIN AddressMaster AM WITH (NOLOCK) ON AM.AddressID = CCR.AddressID
									  INNER JOIN ZIPCodeMaster ZM WITH (NOLOCK) ON ZM.ZIPCodeID = AM.ZIPCodeID
									  LEFT JOIN [dbo].CandidateResume CR WITH (NOLOCK) ON CR.CandidateID = CM.CandidateID
								 WHERE  CM.ProfileUpdatedOn >= DATEADD(YEAR, -2, GETDATE())  and CM.CompanyID  = 14
								 AND ((@IsMileSet = 0  and 1=1)
										OR ( @IsMileSet = 1 and 
										ROUND((@geo1.STDistance(GEOGRAPHY ::Point(ISNULL(Latitude, 0), ISNULL(Longitude, 0), 4326))) / 1609.344, 2) <= @MILES))
									 AND EXISTS
									 (
										 SELECT 1
										 FROM @CanList CF 
										 WHERE CF.CandidateID = CM.CandidateID and CF.CountryId  = CM.CountryID
									 )
									 AND CR.ResumeContent is not null
                  
                             ) x
                             ORDER BY Miles ASC,
                                      profiledate DESC;
                         END;

                     ELSE
                         BEGIN
                             EmptyData:
                             SELECT 0 AS CandidateID,
                                    'Sample Resume' AS ResumeText
                                    --,1 AS LastUpdate;
                         END;

		    
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
             SELECT 0 AS CandidateID,
                    'Sample Resume' AS ResumeText,
                    1 AS LastUpdate;
         END CATCH;
     END;

GO

