CREATE PROCEDURE [dbo].[Usp_JobCollectionDumpProcess]
-- =================================================
-- Author:		Sandip Patel
-- Create date:	27 Nov 2020
-- Description:		
	/*
	4 – Move Process
						JobCollection  table  -  Target
						&
						TempJobCollection Table - Source.

						JC.JVID = Tmp.JVID
						When matched and JC.EDT <= Tmp.EDT
							Then Update JC records from Tmp records WITH Current Datetime.
						When matched and JC.EDT > Tmp.EDT
							Then Update JC.IsExpired = 1
						When not matched by target 
							Then Insert into JC from Tmp
						When not matched by source and JC.EDT < Getdate()
							Then Update JC.IsExpired = 1 
					5 – Expired Job move process
							Dump to Expired jobs to Temp table / CTE table from JobCollection table Where IsExpired =1.
							Move those jobs to Archive Table (new table JobCollectionArchive). 
							Delete those jobs from JobCollection Table.

Change History
SrNo		Updated ON		UpdatedBy					Desc
1			27-Oct-2025		Sandip Patel			Stop importing due to New functionality implemented. It return nothing only.
	*/
-- =============================================
AS
BEGIN
 
 Select 0
 /*
BEGIN TRY 

 
DECLARE @msg varchar(150) = '';
 
DECLARE @Inc  INT = 10000,  @max int,  @min int = 1
  

IF OBJECT_ID('Tempdb..#JOBIDs') IS NOT NULL
BEGIN
	DROP Table dbo.#JOBIDs
END
--Select @min = MIN(TempJobCollectionID), @max = max(TempJobCollectionID) from TheSpectrumCareers.dbo.[TempJobCollection] AS TJC WITH(NOLOCK) where ExpirationDate >= DATEADD(day,-7,GETDATE())  
 Select ROW_NUMBER() OVER(Order by TempJobCollectionID asc) Srno, TempJobCollectionID  INTO #JOBIDs
	from TheSpectrumCareers.dbo.[TempJobCollection] AS TJC WITH(NOLOCK) 
		where  CAST(CreatedDate as date)  >= CAST(DATEADD(day,-1,GETDATE()) as Date) 
		and (ZipCode is not null and ZipCode <> '')
 
DECLARE @ReturnID2 INT  = 0 ,@JobsCnt int =0, @JobsCntText varchar(150)  = ''
SELECT @JobsCnt = Count(1) from #JOBIDs; 
Select @max = max(Srno)  from #JOBIDs
--Select *  from #JOBIDs order by 1 asc
--Select @min  ,  @max

WHILE @min <= @max
BEGIN
	--SELECT 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa'
	DECLARE @StartID int = 0, @EndID int = 0 
	Select @StartID = TempJobCollectionID from #JOBIDs WHERE Srno = @min
	Select @EndID = TempJobCollectionID from #JOBIDs WHERE Srno = @min + @Inc
		IF @EndID = 0
		BEGIN
			Select @EndID = TempJobCollectionID from #JOBIDs WHERE Srno = @max
		END
		  ---- UPDATE Statement 
		BEGIN TRY	 
	       UPDATE SJ SET [Client] = TJC.Client
	                   ,[JobTitle] = TJC.JobTitle 
	                   ,[Source] = 'Direct Employer' 
	                   ,[Location] = TJC.Location 
	                   ,[ZipCode] = TJC.ZipCode 
	                   ,[JobDescription] = TJC.JobDescription 
	                   ,[IsActive] = isnull(TJC.IsActive,1) 
	                   ,[ExpirationDate] = TJC.ExpirationDate 
	                   ,[CreatedDate] = ISNULL(TJC.CreatedDate,Getdate())
				       ,IsExpired = CASE WHEN SJ.[ExpirationDate] > TJC.ExpirationDate THEN 1 ELSE 0 END
					   ,JobScrapingCompanyID =  c.JobScrapingCompanyID
				--Select TJC.TempJobCollectionID  ,  TJC.JVID ,SJ.JobCollectionID, SJ.JVID
	       FROM TheSpectrumCareers.dbo.[TempJobCollection] AS TJC WITH(NOLOCK)
				inner join  dbo.JobCollection as SJ WITH(NOLOCK) on TJC.JVID = SJ.JVID
				LEFT JOIN 	JobScrapingCompany C WITH(NOLOCK)  ON TJC.Client  = c.Company 
	                 Where ----  TJC.ExpirationDate >= DATEADD(day,-7,GETDATE()) AND  
					    (TJC.ZipCode is not null and TJC.ZipCode <> '')
						AND TJC.TempJobCollectionID between @StartID and @EndID
						AND TJC.JVID IS NOT NULL  OPTION (RECOMPILE);


		 --------------- Insert Statement
		INSERT INTO dbo.JobCollection (Client,JobTitle,IsActive,[Source], Location,  ZipCode,JobDescription, JVID,ExpirationDate, CreatedDate, JobScrapingCompanyID)
		Select TJC.Client,TJC.JobTitle,isnull(TJC.IsActive,1), 'Direct Employer' ,TJC.Location,TJC.ZipCode,TJC.JobDescription,TJC.JVID,
			TJC.ExpirationDate,ISNULL(TJC.CreatedDate,Getdate()), c.JobScrapingCompanyID
        -------- Select Count(1) 
		FROM  TheSpectrumCareers.dbo.[TempJobCollection] AS TJC WITH(NOLOCK) 
         LEFT JOIN dbo.JobCollection JC WITH(NOLOCK) ON JC.JVID = TJC.JVID
		 LEFT JOIN JobScrapingCompany C WITH(NOLOCK)  ON TJC.Client  = c.Company 
         Where JC.JVID is null and TJC.JVID IS NOT NULL 
			-----AND TJC.ExpirationDate >= DATEADD(day,-7,GETDATE()) 
			AND   (TJC.ZipCode is not null and TJC.ZipCode <> '')
			AND TJC.TempJobCollectionID Between  @StartID and @EndID OPTION (RECOMPILE);

		insert into JobCollectionImportLog(Range,DateTime,LoopingNo) 
		values (CONCAT(CAST(@StartID as varchar(20)), ' - ', CAST(@EndID as varchar(20))) ,getdate(), @min)

		END TRY
		BEGIN CATCH 
			EXEC [uspErrorHandling] 
		END CATCH
       
 
 
	--Select @min as [min], @Max [Max], @StartID as [Start], @EndID  [End],'done'
	 SET @min = @min + @Inc
 End
  
   

		SELECT @JobsCntText = 'Total'+ STR(ISNULL(@JobsCnt,0)) +' Direct employer jobs are moved to JobCollection table.'
		--Select @JobsCntText
		EXEC [dbo].[usp_IU_EmailNotificationToUser] 
								@EmailTo	= 'deepali@rangam.com;sandippatel@rangam.com;pradeepmohanta@rangam.com',
								--@EmailBCC	= 'sandippatel@rangam.com',
								@EmailCC	= 'kedarhukeri@rangam.com',
								--@EmailTo	= 'deepali@rangam.com;sandippatel@rangam.com'  ,
								--@EmailBCC	= NULL, 
								--@EmailCC	= NULL,

								@EmailSubject   = 'Direct employer jobs moved successfuly.',
								@EmailBody		= @JobsCntText,
								@FromEmailID	= 1,
								@SenderUserID	= 1,
								@ID = @ReturnID2

	select 'Direct employer jobs are moved to JobCollection table.' as msg
	 

	
	IF OBJECT_ID('Tempdb..#JOBIDs') IS NOT NULL
	BEGIN
		DROP Table dbo.#JOBIDs
	END


END TRY 
BEGIN CATCH 
	Select 'Error getting while moving data from TSC to TalentArbor' as msg 
	 

	EXEC [uspErrorHandling]  --Added by Kunal For Temporary Error Check 

	SELECT @JobsCntText = 'Total'+ STR(ISNULL(@JobsCnt,0)) +' Direct employer jobs are not import.'
		--Select @JobsCntText
		EXEC [dbo].[usp_IU_EmailNotificationToUser] 
								@EmailTo	= 'deepali@rangam.com;sandippatel@rangam.com;pradeepmohanta@rangam.com',
								--@EmailBCC	= 'sandippatel@rangam.com',
								@EmailCC	= 'kedarhukeri@rangam.com',
								--@EmailTo	= 'deepali@rangam.com;sandippatel@rangam.com'  ,
								--@EmailBCC	= NULL, 
								--@EmailCC	= NULL,

								@EmailSubject   = 'Direct employer jobs are fail to import.',
								@EmailBody		= @JobsCntText,
								@FromEmailID	= 1,
								@SenderUserID	= 1,
								@ID = @ReturnID2

	IF OBJECT_ID('Tempdb..#JOBIDs') IS NOT NULL
	BEGIN
		DROP Table dbo.#JOBIDs
	END
END CATCH

*/

END

GO

