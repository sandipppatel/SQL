CREATE PROCEDURE [Usp_AI_UploadScrapJob] 
/*
Author		: Sandip PAtel.
Created On	: 02/Mar/2022
Description	: Greb the jobs from portal using ML. And Upload the Scrap jobs to database.
Parameters	: 
		EXEC  [dbo].[Usp_AI_UploadScrapJob] 
*/
	@Client			[varchar](250)	= NULL,
	@JobTitle		[varchar](250)	= '',
	@ScrapJobsDate	Datetime		= NUll,
	@Location		[varchar](105)	= NULL,
	@Href			[varchar](255)	= NULL,
	@JobDescription [varchar](max)	= NULL,
	@OtherDetails	[varchar](4000) = NULL,
	@Functions		[varchar](100)  = NULL,
	@JobID			[varchar](100)	= NULL
AS
BEGIN
        BEGIN TRY
            SET NOCOUNT ON;
			DECLARE @ScrapJobsID INT = 0, @JobCollectionID INT  = 0
			SET @Client = LTRIM(RTRIM(@Client));
			IF NOT EXISTS(Select 1 from [ScrapJobs] WITH(NOLOCK) WHERE JobID = LTRIM(RTRIM(@JobID )))
			BEGIN
				INSERT INTO dbo.[ScrapJobs]
				( Client
				  ,JobTitle		
				 ,ScrapJobsDate	
				 ,Location		
				 ,Href			
				 ,JobDescription 
				 ,OtherDetails	
				 ,Functions		
				 ,JobID)			
				Select @Client
				,@JobTitle		
				,@ScrapJobsDate	
				,@Location		
				,@Href			
				,@JobDescription 
				,@OtherDetails	
				,@Functions		
				,@JobID
				
				SET @ScrapJobsID = Ident_Current('ScrapJobs')

				INSERT INTO dbo.JobCollection
				(	Client
					,JobTitle
					,Source
					,Location
					,ZipCode
					,JobDescription
					,IsActive
					,PAI
					,EAI
					,DAI
					,LAI
					,CreatedDate
					,IsExpired
					,JVID
					,ExpirationDate)
				SElect @Client, @JobTitle, 'AI Service', @Location, null, @JobDescription,1,0,0,0,CASE WHEN @Location = 'Remote' THEN 90.00 ELSE 0 END ,@ScrapJobsDate,0,@JobID,DATEADD(day,15,@ScrapJobsDate)

				SET @JobCollectionID = Ident_Current('JobCollection')
					
				INSERT INTO [dbo].[ScrapJobsToJobCollectionTxn]
							([ScrapJobsID] ,
							JobCollectionID )
					Select @ScrapJobsID , @JobCollectionID

				INSERT INTO DBO.JobCollectionScore(JobCollectionID
										,LAI
										,ScoreDate)
					SELECT @JobCollectionID, CASE WHEN @Location = 'Remote' THEN 90.00 ELSE 0 END, @ScrapJobsDate

				IF NOT EXISTS(Select 1 From [dbo].[JobScrapingCompany] with(nolock) where Company = @Client)
				BEGIN
					INSERT INTO dbo.JobScrapingCompany(
								Company
								,FileName
								,IsActive)
						Select @Client, @Client + '.xml', 1 
				END

				Select 'Save Successfully' as Msg

			END

			SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;

END

GO

