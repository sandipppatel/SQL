
CREATE PROCEDURE[Usp_SC_Send_Indicator_Alert]
-- =============================================
-- Author: Haresh Kyada
-- Create date:	18/02/2022
-- Description:	Send email notification based on create alert for indicator 
-- if job score is not click or view than deduct the click from user subscription plan
-- =============================================
AS
BEGIN
	
	SET NOCOUNT ON;
	BEGIN TRY
			 
			SELECT 
			RowNum=ROW_NUMBER()OVER(ORDER BY ss.SubscribeScoreID DESC)
			,JobScrapingCompanyID
			,EmailTo
			,NoofJobs
			,JAIScore
			,LAIScore
			,CreatedBy
			INTO #tmpSchedule FROM SubscribeScore SS WITH(NOLOCK)	
			INNER JOIN SubscribeScoreScheduleTxn SST WITH(NOLOCK)
				ON SST.SubscribeScoreID=SS.SubscribeScoreID
			left join Schedule S WITH(NOLOCK)
				ON S.ScheduleId=SST.ScheduleId			
			WHERE SST.ScheduleId in(
						 
			SELECT	s.ScheduleId 
			FROM	Schedule s WITH(NOLOCK)		
			WHERE	s.ScheduleType = 'Hourly'
				and GetDate() between DATEADD(Hour, s.StartHour, DATEADD(minute, s.StartMin, s.StartDate)) and Coalesce(s.EndDate,'12/12/2078') 
		
	
			UNION
	
			SELECT	s.ScheduleId 
			FROM	Schedule s  WITH(NOLOCK)
				INNER JOIN ScheduleJob j  WITH(NOLOCK) ON s.ScheduleId = s.ScheduleId
			WHERE	s.ScheduleType = 'Daily'
				and GetDate() between s.StartDate and Coalesce(s.EndDate,'12/12/2078') 
				and (s.StartHour*60) + s.StartMin = (DatePart(hour,GetDate())*60) + DatePart(minute,GetDate())
	
			UNION
	
			SELECT	s.ScheduleId 
			FROM	Schedule s  WITH(NOLOCK)
				INNER JOIN ScheduleJob j  WITH(NOLOCK)ON s.ScheduleId = s.ScheduleId
				INNER JOIN ScheduleWeek w  WITH(NOLOCK)ON w.ScheduleId = s.ScheduleId
			WHERE	s.ScheduleType = 'Weekly'
				and GetDate() between s.StartDate and Coalesce(s.EndDate,'12/12/2078') 
				and DATEPART (weekday , GetDate()) = w.WeekDayId
				and ((s.StartHour*60) + s.StartMin) <= (DatePart(hour,GetDate())*60) + DatePart(minute,GetDate()) 

			UNION
	
			SELECT	s.ScheduleId 
			FROM	Schedule s  WITH(NOLOCK)
				INNER JOIN ScheduleJob j  WITH(NOLOCK)ON s.ScheduleId = s.ScheduleId
				INNER JOIN ScheduleWeek w  WITH(NOLOCK)ON w.ScheduleId = s.ScheduleId
			WHERE	s.ScheduleType = 'WeeklySkip'
				and GetDate() between s.StartDate and Coalesce(s.EndDate,'12/12/2078') 
				and DATEPART (weekday , GetDate()) = w.WeekDayId
				and ((s.StartHour*60) + s.StartMin) <= (DatePart(hour,GetDate())*60) + DatePart(minute,GetDate()) -- time
	
			UNION
	
			SELECT	s.ScheduleId 
			FROM	Schedule s  WITH(NOLOCK)
				INNER JOIN ScheduleWeek w  WITH(NOLOCK)ON w.ScheduleId = s.ScheduleId
				INNER JOIN ScheduleMonth m  WITH(NOLOCK)ON m.ScheduleId = s.ScheduleId
			WHERE	s.ScheduleType = 'WeekNumber'
				and GetDate() between s.StartDate and Coalesce(s.EndDate,'12/12/2078') 
				and w.WeekDayId = DATEPART (weekday , GetDate())
				and m.MonthId = DATEPART (month , GetDate())
				and s.WeekOfMonth = (datepart(ww,GetDate())) + 1 - datepart(ww,dateadd(dd,-(datepart(dd,GetDate())-1),GetDate()))
				and ((s.StartHour*60) + s.StartMin) <= (DatePart(hour,GetDate())*60) + DatePart(minute,GetDate()) 
		
	
			UNION
	
			SELECT	s.ScheduleId 
			FROM	Schedule s  WITH(NOLOCK)
				INNER JOIN ScheduleMonth m  WITH(NOLOCK)ON m.ScheduleId = s.ScheduleId
				INNER JOIN ScheduleDay d  WITH(NOLOCK)ON d.ScheduleId = s.ScheduleId
			WHERE	s.ScheduleType = 'Monthly'
				and GetDate() between s.StartDate and Coalesce(s.EndDate,'12/12/2078') 
				and DATEPART (month , GetDate()) = m.MonthId
				and (DATEPART (day , GetDate()) = d.DayId)
				and ((s.StartHour*60) + s.StartMin) <= (DatePart(hour,GetDate())*60) + DatePart(minute,GetDate()) 
			
			UNION
	
			SELECT	s.ScheduleId 
			FROM	Schedule s  WITH(NOLOCK)
				INNER JOIN ScheduleJob j  WITH(NOLOCK)ON s.ScheduleId = s.ScheduleId
			WHERE	s.ScheduleType = 'Once'
				and GetDate() between s.StartDate and Coalesce(s.EndDate,'12/12/2078') 
				and ((s.StartHour*60) + s.StartMin) <= (DatePart(hour,GetDate())*60) + DatePart(minute,GetDate()) 		
		)

		
		DECLARE @Min INT=1,@Max int=0

		SELECT @Max=MAX(RowNum) FROM #tmpSchedule

		--set email template
		DECLARE @Body VARCHAR(MAX),@Subject VARCHAR(1024)
		SELECT @Body=Body,@Subject=Subject FROM TenantTemplateTxn WITH(NOLOCK) WHERE Title='Indicator Alert'

		WHILE(@Min<=@Max)
			BEGIN
				DECLARE @Table VARCHAR(MAX)=''
				DECLARE @NoofJobs INT,@CreatedBy INT=0
				DECLARE @EmailTo VARCHAR(MAX)=''
				DECLARE @JAIScoreCondition INT=0,@LAIScoreCondition INT=0

				--Set from Schedule table
				SELECT @NoofJobs=NoofJobs
					,@EmailTo=EmailTo
					,@CreatedBy=CreatedBy 
					,@JAIScoreCondition=JAIScore
					,@LAIScoreCondition=LAIScore
					FROM #tmpSchedule TC WHERE  TC.RowNum=@Min
				
				SELECT JobTitle
					,Location
					,JCS.PAI
					,JCS.LAI 
					,ScannedViewJobID
					,CandidateCount=(SELECT Count(0) FROM resumematch RM WITH(NOLOCK) WHERE RM.RequirementID=JC.JobCollectionID)
					,JobCollectionID
					,TotalMatchCount=Count(0) OVER() 
				INTO #Final FROM JobCollection JC WITH(NOLOCK)
				INNER JOIN JoBCollectionScore JCS WITH(NOLOCK)
					ON JCS.JobCollectionID=JC.JobCollectionID
				INNER JOIN #tmpSchedule TC 
					ON TC.JobScrapingCompanyID=JC.JobScrapingCompanyID AND TC.RowNum=@Min
				LEFT JOIN (SELECT JobcollectionID
								,MAX(ScannedViewJobID) ScannedViewJobID
								,ROW_NUMBER() OVER (PARTITION BY JobcollectionID ORDER BY JobcollectionID DESC )RowNumScn
							FROM ScannedViewJob SC WITH(NOLOCK) 
							GROUP BY JobcollectionID
							)ScnaJob ON ScnaJob.JobCollectionID=JC.JobCollectionID AND RowNumScn=1
				WHERE JCS.PAI>=TC.JAIScore AND JCS.LAI>=TC.LAIScore
				ORDER BY JCS.PAI DESC,
					JCS.LAI DESC,
					JC.JobCollectionID
				OFFSET 0 ROWS FETCH NEXT @NoofJobs ROWS ONLY

				DECLARE @cnt int=0
				SELECT @cnt=COUNT(0) FROM #Final

				IF (@cnt>1 AND LEN(@EmailTo)>0 AND @CreatedBy>0)
					BEGIN
						SELECT @Table = @Table +'<tr><td></td>' +
						'<td style=" vertical-align: bottom; font-family: Poppins; font-style: normal; font-weight: normal; font-size: 14px; line-height: 21px;letter-spacing: 0.3px; color: #55627B; ">'+
						'<img height="10px" src="http://staging.sourceconnect.ai/mail-images/jai-icon.png" />JAI</td>' +
						'<td style=" vertical-align: bottom; font-family: Poppins; font-style: normal; font-weight: normal; font-size: 14px; line-height: 21px; letter-spacing: 0.3px;color: #55627B; ">'+
						'<img height="10px" src="http://staging.sourceconnect.ai/mail-images/lai-icon.png" />LAI</td>' +
						'<td style="font-family: Poppins; font-style: normal; font-weight: normal; font-size: 14px; line-height: 21px; letter-spacing: 0.3px; color: #55627B; ">Qualified <br />Candidates</td>' +							
						'</tr>'
			
			
						SELECT @Table = @Table +
							'<tr style="background: #F8F8F9; border-radius: 8px;margin:8px;">' +
							'<td style="padding:10px;font-weight: bold;vertical-align: middle;"><a href="#" style="font-family: Poppins; font-style: normal; font-weight: 600; font-size: 16px; line-height: 24px;letter-spacing: 0.01em; text-decoration-line: none; color: #0072DD;">'+ISNULL(JobTitle,'')+'</a><br />'+ISNULL(Location,'')+'</td>'+
							'<td style="padding:10px;font-weight: bold;vertical-align: middle;">'+LTRIM(RTRIM(CONVERT(VARCHAR(10),convert(int,(PAI)))))+'</td>'+
							'<td style="padding:10px;font-weight: bold;vertical-align: middle;">'+LTRIM(RTRIM(CONVERT(VARCHAR(10),convert(int,(LAI)))))+'</td>'+
							'<td style="padding:10px;font-weight: bold;vertical-align: middle;">'+LTRIM(RTRIM(CONVERT(VARCHAR(10),CandidateCount)))+'</td>
							</tr>'
						 FROM #Final
			
						SELECT @Table = @Table +'<tr>'+
							'<td colspan="4" style="text-align:center;">'+
							'<a style="background: #9126A6; border-radius: 8px; color: #fff; padding: 9px; text-decoration: none;" href="#">More Jobs</a>'+
							'</td>'+
							'</tr>'

						DECLARE @BodyResult VARCHAR(MAX)=''
						SET @BodyResult=@Body

						--Count Click from subscription

						INSERT INTO ScannedViewJob(JobcollectionID,IsActive,CreatedDate,CreatedBy,ModifyClick)
						SELECT JobCollectionID,1,GETDATE(),@CreatedBy,0 FROM #Final WHERE ScannedViewJobID IS NULL
						--end of count click
						
						DECLARE @TotalMatch INT
						SELECT @TotalMatch=MAX(TotalMatchCount) FROM #Final

						SET @BodyResult=REPLACE(@BodyResult,'#RecordList#',@Table) 
						SET @BodyResult=REPLACE(@BodyResult,'#MatchingJob#',LTRIM(RTRIM(STR(@TotalMatch)))) 
						SET @BodyResult=REPLACE(@BodyResult,'#JAIScore#',@JAIScoreCondition) 
						SET @BodyResult=REPLACE(@BodyResult,'#LAIScore#',@LAIScoreCondition) 
						
						DECLARE @ID INT= 0;
						INSERT INTO EmailToCandidate
							(FromEmailID,
							 EmailTo,
							 EmailSubject,
							 EmailBody,
							 EmailSentDate,
							 EmailSentTypeID,
							 RequirementID,
							 UserID,
							 CompanyID
							)
						VALUES
							(1,
							@EmailTo,
							@Subject,
							@BodyResult,
							GETDATE(),
							1,
							NULL,
							1,
							1)

						SET @ID = IDENT_CURRENT('EmailToCandidate');
						EXEC [dbo].[usp_IU_Replica_EmailToCandidate] @ID;
					END				
				
				DROP TABLE #Final

				SET @Min=@Min+1
			END

		Drop table #tmpSchedule

	

	END TRY
	BEGIN CATCH
		SELECT 0 AS ClientID;
		EXEC dbo.Usperrorhandling;
	END CATCH;
	SET NOCOUNT OFF;
END;

GO

