
CREATE PROCEDURE [Usp_RTN_CandidateRecentSearches] 

/*
-- Author		: Sandip Patel.
-- Create date	: 26-12-2017 
-- Description	: Candidate viewed the recent job count with his recent Search History.
 	Parameters	:	EXEC	 [dbo].[Usp_RTN_CandidateRecentSearches]
							@CandidateID =1242407
*/
--Declare 
@CandidateID INT = 0--1242407
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;

		Create Table #BasicSearchRequirement (RequirementID int)
		   
		Insert into #BasicSearchRequirement
			SELECT RequirementID
			FROM RequirementStatusTxn WITH(NOLOCK)
			WHERE StatusID = 1 

			Union all

			SELECT RST.RequirementID ---, RD.ModifiedDate, rm.CreatedDate
			FROM RequirementStatusTxn RST WITH(NOLOCK) 
				INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RST.RequirementID = RM.RequirementID
				INNER JOIN RequirementDates RD WITH(NOLOCK) ON RD.RequirementID = RM.RequirementID
			WHERE StatusID = 6 and isnull(RD.ModifiedDate, rm.CreatedDate) > DATEADD(D, -15, GETDATE())


		  --SELECT * from #BasicSearchRequirement

             DECLARE @Keywords NVARCHAR(4000)= NULL, @CityIDs VARCHAR(200)= NULL, @Zipcode VARCHAR(15)= '', @Miles INT  = 10 ;

             CREATE TABLE #CandidateRecentKeywords
             (ID       INT IDENTITY(1, 1),
              Keywords VARCHAR(4000),
              Zipcode  VARCHAR(15),
              Cities   VARCHAR(200),
              CitiID   INT,
              Cnt      INT,
		    ORGString VARCHAR(4000)
             );
             INSERT INTO #CandidateRecentKeywords
             (Keywords,
              Zipcode,
              Cities,
		    CitiID,
		    ORGString
             )
                  --Select DIstinct top 5 * from (
				SELECT top 5  CASE WHEN SearchKeywords IS NOT NULL THEN
								    ISNULL([dbo].[udf_ProperStringforFullTextSearch](SearchKeywords),'""') 
								    ELSE '""' END
								    AS  NewSearchKeywords,
                                 CASE WHEN LEN(Zipcode) = 4 THEN '0' + LTRIM(STR(Zipcode))
								WHEN LEN(Zipcode) = 3 THEN '00' + LTRIM(STR(Zipcode))
								WHEN LEN(Zipcode) = 2 THEN '000' + LTRIM(STR(Zipcode))
								WHEN LEN(Zipcode) = 1 THEN '0000' + LTRIM(STR(Zipcode))
								ELSE 
								 LTRIM(STR(Zipcode))
								 END ,
                                 Cities,
						   CityID = (SElect top 1 CityID from CityMaster C WITH(NOLOCK) WHERE C.CityName = [dbo].CandidateSearchHistory.Cities),
						   SearchKeywords
                    FROM [dbo].CandidateSearchHistory WITH (NOLOCK)
                    WHERE CandidateID = @CandidateID  ORDER BY SearchedOn DESC 
				--) X

		--Select * from #CandidateRecentKeywords


             DECLARE @MIN INT= 1;
             WHILE @MIN <=
             (
                 SELECT MAX(ID)
                 FROM #CandidateRecentKeywords
             )
                 BEGIN
					SELECT @Keywords = Keywords,
						  @CityIDs = Cities,
						  @Zipcode = Zipcode
					FROM #CandidateRecentKeywords
					WHERE ID = @MIN;


	 				
							 DECLARE @HighLatitude FLOAT;
							 DECLARE @LowLatitude FLOAT;
							 DECLARE @HighLongitude FLOAT;
							 DECLARE @LowLongitude FLOAT;
							 DECLARE @StartLatitude FLOAT;
							 DECLARE @StartLongitude FLOAT;
							 DECLARE @LatitudeRange FLOAT;
							 DECLARE @LongitudeRange FLOAT;


							 IF(@Zipcode <> ''
							    AND @ZipCode IS NOT NULL)
								BEGIN
								    --PRINT @Zipcode
								    --DECLARE @Miles int = 2;

								    SELECT @StartLatitude = Latitude,
										 @StartLongitude = Longitude
								    FROM Zipcodemaster WITH (NOLOCK)
								    WHERE CAST(ZipCode  as VARCHAR(15))= CAST(@Zipcode as VARCHAR(15));

								    SET @LongitudeRange = @Miles / (((COS(@StartLatitude * PI() / 180) * 6076.0) / 5280.0) * 60);
								    SET @LatitudeRange = @Miles / 69.045454545454545454545454545455;
								    SET @HighLatitude = @StartLatitude + SQRT(@Miles * @Miles / 4766.8999155991);
								    SET @LowLatitude = 2 * @StartLatitude - @HighLatitude;
								    SET @HighLongitude = (@StartLongitude + SQRT(@Miles * @Miles / (4784.39411916406 * COS(2 * @StartLatitude / 114.591559026165) * COS(2 * @StartLatitude / 114.591559026165))));
								    SET @LowLongitude = 2 * @StartLongitude - @HighLongitude;
								END
							 ELSE 
								BEGIN
								    SET @Zipcode = ''
								END

						  
					    ; WITH AA AS(	  
							 SELECT DISTINCT
								   RM.RequirementID
							 FROM RequirementMASter RM WITH (NOLOCK)
								 INNER JOIN #BasicSearchRequirement BSR WITH (NOLOCK) ON rm.RequirementID = BSR.RequirementID
								 LEFT OUTER JOIN JobTitleMASter JT WITH (NOLOCK) ON RM.JobTitleID = JT.JobTitleID
								 LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID
								 LEFT OUTER JOIN AddressMASter AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID
								 LEFT OUTER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID
								 LEFT OUTER JOIN CityMaster CM WITH (NOLOCK) ON CM.CityID = ZCM.CityID
								 LEFT OUTER JOIN StateMaster SM WITH (NOLOCK) ON SM.StateID = CM.StateID
							 WHERE ((@Zipcode <> '' and zcm.Longitude BETWEEN @LowLongitude
														 AND @HighLongitude
													 AND ZCM.Latitude BETWEEN @LowLatitude
														 AND @HighLatitude)
								    OR (@Zipcode = '' and 1=1))
								    AND (((@Keywords <> '""' and @Keywords IS NOT NULL) and (CONTAINS(JT.JobTitleText, @Keywords)
								    OR CONTAINS(RM.RequirementJobDescription, @Keywords)))
								    OR (@Keywords = '""' OR @Keywords IS NULL) and 1=1)
								)
								UPDATE #CandidateRecentKeywords
								   SET
									  Cnt = (Select count(1) from AA )  
								 WHERE #CandidateRecentKeywords.ID = @MIN 
							  

						SET @MIN = @MIN + 1;

                 END;


             IF NOT EXISTS
             (
                 SELECT 1
                 FROM #CandidateRecentKeywords
             )
                 BEGIN
                     SELECT *
                     FROM UDF_GetSPStatusAndMessage(0, 138);
                     RETURN;
                 END
		   ELSE
			 BEGIN
				SELECT  
				  ID,
				  --ISNULL(ORGString,Zipcode)  as Keywords ,
				  ORGString as Keywords ,
				  T.Zipcode ,
				  CM.CityName as Cities  ,
				  CM.CityID as CitiID  ,
				  Cnt,
				  SM.StateShortName
				FROM #CandidateRecentKeywords T
				    Left join ZipcodeMaster ZM WITH(NOLOCK) ON  CAST(T.ZipCode  as VARCHAR(15))= CAST(ZM.Zipcode as VARCHAR(15))  
				    Left join CityMaster CM WITH(NOLOCK) ON CM.CityID = ZM.CityID
				    Left join StateMaster SM WITH (NOLOCK) ON SM.StateID = CM.StateID
			 END;
			 DROP TABLE #CandidateRecentKeywords
			 DROP TABLE #BasicSearchRequirement
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
             SELECT *
             FROM UDF_GetSPStatusAndMessage(0, 138);
         END CATCH;
     END;

GO

