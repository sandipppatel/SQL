




CREATE PROCEDURE [Usp_RTN_CandidateRecentSearcheslists] 

/*
-- Author		: Kunal Adhikari.
-- Create date	: 03-05-2923 
-- Description	: Candidate viewed the recent job count with his recent Search History.
 	Parameters	:	EXEC	 [dbo].[Usp_RTN_CandidateRecentSearches]
							@CandidateID =1242407
*/
--Declare 
@CandidateID INT = 0--1250847--1242407
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;

		

		  --SELECT * from #BasicSearchRequirement

             DECLARE @Keywords NVARCHAR(4000)= NULL, @CityIDs VARCHAR(200)= NULL, @Zipcode VARCHAR(15)= '', @Miles INT  = 10 
			 DECLARE @zipcode1 VARCHAR(200)='',@cities VARCHAR(200)='',@states VARCHAR(200)='',@tempzipcodes VARCHAR(500)
			  DECLARE @countryname VARCHAR(100)

			  SET @countryname=(SELECT TOP 1 Countryname FROM CountryMaster COM WITH(NOLOCK) 
			  INNER JOIN CandidateSearchHistory CSH WITH (NOLOCK) ON CSH.CountryID=COM.CountryID
                    WHERE CSH.CandidateID = @candidateid)
			  --declare @tmp varchar(500)
			  --SET @tmp = ''
			 --DECLARE @zipcode1 VARCHAR(200)='',@cities VARCHAR(200)='',@states VARCHAR(200)=''
            

			IF OBJECT_ID(N'tempdb..#CandidateRecentKeywords') IS NOT NULL
			BEGIN
			DROP TABLE #CandidateRecentKeywords
			END

			 CREATE TABLE #CandidateRecentKeywords
             (ID       INT IDENTITY(1, 1),
              Keywords VARCHAR(4000),
              Zipcode  VARCHAR(200),--VARCHAR(15),
			  zipcodeNames VARCHAR(500),--added by kunal
              Cities   VARCHAR(200),
              CitiID   INT,
			  citynames VARCHAR(500),--added by kunal
			  states VARCHAR(200),--added by kunal
			  statenames VARCHAR(500),--added by kunal
             -- Cnt      INT,
			  ORGString VARCHAR(4000),
			  CountryID INT,
			  CountryName VARCHAR(100)
			
             );

             INSERT INTO #CandidateRecentKeywords
             (Keywords,
              Zipcode,
              Cities,
			  CitiID,
		      ORGString,
			  states,
			  CountryID
			  ,CountryName
             )
                  --Select DIstinct top 5 * from (
				SELECT top 5  --CASE WHEN SearchKeywords IS NOT NULL THEN
								    --ISNULL([dbo].[udf_ProperStringforFullTextSearch](SearchKeywords),'""') 
								    --ELSE '""' END
									SearchKeywords
								    AS  NewSearchKeywords,
                                 CASE WHEN LEN(Zipcode) = 4 THEN '0' + LTRIM(STR(Zipcode))
								WHEN LEN(Zipcode) = 3 THEN '00' + LTRIM(STR(Zipcode))
								WHEN LEN(Zipcode) = 2 THEN '000' + LTRIM(STR(Zipcode))
								WHEN LEN(Zipcode) = 1 THEN '0000' + LTRIM(STR(Zipcode))
								ELSE 
								 LTRIM(STR(Zipcode))
								 END AS
								Zipcode,
                                 Cities,
						   CityID = (SElect top 1 CityID from CityMaster C WITH(NOLOCK) WHERE C.CityName = [dbo].CandidateSearchHistory.Cities),
						   SearchKeywords,	states,CountryID,@countryname
                    FROM [dbo].CandidateSearchHistory WITH (NOLOCK)
                    WHERE CandidateID = @candidateid  ORDER BY SearchedOn DESC 
				--) X

			  

			SELECT ID,Keywords,zipcode,
			zipcodeNames=(SELECT dbo.fnCityStateorZipCodeNames(zipcode,'','')),
			cities,
			citynames=(SELECT dbo.fnCityStateorZipCodeNames('',cities,'')),states,
			statenames=(SELECT dbo.fnCityStateorZipCodeNames('','',states)),
			CountryID,CountryName
			 FROM #CandidateRecentKeywords
			
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
             SELECT *
             FROM UDF_GetSPStatusAndMessage(0, 138);
         END CATCH;
     END;

GO

