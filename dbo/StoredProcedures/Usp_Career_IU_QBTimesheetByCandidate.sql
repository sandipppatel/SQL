
CREATE PROCEDURE [dbo].[Usp_Career_IU_QBTimesheetByCandidate]
	-- =============================================
	-- Author		: Shailesh Desai
	-- Create date	: 01-FEB-2021
	-- Description	: Insert or update QBTimesheet & QBTimesheetWorkedHours
	-- Parameters	: Exec [Usp_Career_IU_QBTimesheetByCandidate] 55,2191,9,'Update1',true,202,2,'02:00,01:00,02:00,10:00,08:00,00:00,01:50',2016,0

	-- Updated By   : Shailesh Desai 
	-- Description  : Add IsDeleted Flag in Table
	--					Updated by Shailesh on 14/12/2016
	--					Add IsApproved Flag in Table
	--					Updated by Shailesh on 16/08/2017
	--					Add Table Value Parameteries Query
	-- =============================================
	-- =============================================
	-- Revised By: Shailesh Desai on 09 FEB 2023 : timesheet date selection issue raised by consultant (requester: Gaurang Shah)
	-- =============================================
	@QBTimesheetID INT = 0
	,@EmploymentMasterID int = 0    
    ,@ClientID int = 0
    ,@QBTWeekNo int = 0	
	,@QBTYear int = 0
	,@IsDeleted bit = 0
	,@Userid int = 0
	,@IsApproved Bit = 0
	,@IsSubmit   BIT = 0
	,@IsSendEmail BIT = 0
	,@QBTimeSheetTVP QBTimesheetType READONLY
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT, @QBTDated varchar(500) = NULL
		DECLARE @LogInUrl VARCHAR(150)= NULL;

		SET @LogInUrl =(SELECT KeyValue from AppConfig where CompanyID=1 and KeyText='SiteURL.SourceAbled') 


			--DECLARE @StartDate DATE =DATEADD(wk, DATEDIFF(wk, 7, '1/1/' + convert(varchar(6),@QBTYear)) + (@QBTWeekNo-1), 7)
			--  , @EndDate DATE =DATEADD(wk, DATEDIFF(wk, 5, '1/1/' + convert(varchar(6),@QBTYear)) + (@QBTWeekNo-1), 6)

			--declare @tbl as table(ID int identity,
			--	WeekDates datetime  
			--	)

			--insert into @tbl(WeekDates)
			--SELECT  DATEADD(DAY, nbr - 1, @StartDate) as CurrentWeekDates
			--FROM    ( SELECT    ROW_NUMBER() OVER ( ORDER BY c.object_id ) AS Nbr
			--		  FROM      sys.columns c
			--		) nbrs
			--WHERE   nbr - 1 <= DATEDIFF(DAY, @StartDate, @EndDate)

			DECLARE @SNo INT= 0, @ENo INT= 6, @DayName VARCHAR(15)= '',@QBTYearP INT = 0;
			IF @QBTWeekNo = 53 
			BEGIN
				SET @QBTYearP = @QBTYear - 1
			END
			 SET @DayName =
			 (
				SELECT DayName
				FROM DBO.UDF_GetClientStartWeekDays(@ClientID)
				WHERE ID = 1
			 );
			 
			 IF 'Saturday' = @DayName
				BEGIN
				    SELECT @SNo = @SNo - 2,
						 @ENo = @ENo - 2;
				END;
			 ELSE
			 IF 'Sunday' = @DayName  -- @DayName
				BEGIN
				    SELECT @SNo = @SNo - 1,
						 @ENo = @ENo - 1;
				END;
			 ELSE
			 IF 'Monday' = @DayName
				BEGIN
				    SELECT @SNo = @SNo,
						 @ENo = @ENo;
				END;
			 ELSE
			 IF 'Tuesday' = @DayName
				BEGIN
				    SELECT @SNo = @SNo + 1,
						 @ENo = @ENo + 1;
				END;
			 ELSE
			 IF 'Wednesday' = @DayName
				BEGIN
				    SELECT @SNo = @SNo + 2,
						 @ENo = @ENo + 2;
				END;
			 ELSE
			 IF 'Thursday' = @DayName
				BEGIN
				    SELECT @SNo = @SNo + 3,
						 @ENo = @ENo + 3;
				END;
			 ELSE
			 IF 'Friday' = @DayName
				BEGIN
				    SELECT @SNo = @SNo + 4,
						 @ENo = @ENo + 4;
				END;;;;;;
			 DECLARE @StartDate DATE, @EndDate DATE;
			 WITH CTE
				 AS (SELECT DATEADD(WEEK, DATEDIFF(WEEK, 1, DATEADD(WK, NUMBER, +STR(@QBTYear)+'-01-01')), @SNo) AS StartDate,
						  DATEADD(WEEK, DATEDIFF(WEEK, 1, DATEADD(WK, NUMBER, STR(@QBTYear)+'-01-01')), @ENo) AS EndDate
					FROM
					(
					    SELECT DISTINCT
							 number
					    FROM master.dbo.spt_values
					    WHERE name IS NULL
					) n
					WHERE DATEADD(wk, number, STR(@QBTYear)+'-01-01') <= STR(@QBTYear)+'-12-31')
				 SELECT @StartDate = StartDate,
					   @EndDate = EndDate
				 FROM CTE
				 WHERE --YEAR(StartDate) = @QBTYear OR Year(EndDate) = @QBTYear
					  (
						(
						  @QBTYearP = 0
						  AND YEAR(StartDate) = @QBTYear
						  OR Year(EndDate) = @QBTYear
						)
						OR (
						  @QBTYearP <> 0
						  AND YEAR(StartDate) = @QBTYearP
						  OR Year(EndDate) = @QBTYearP
						)
					  )
					  AND CAST(LTRIM(STR(CASE
										WHEN 7-DATEPART(dw, DATEADD(dd, 1, DATEADD(yy, DATEDIFF(yy, 0, StartDate), 0))) < 2
										THEN DATEPART(wk, StartDate)
										ELSE DATEPART(wk, StartDate)
									 END)) AS INT) = @QBTWeekNo;
			 DECLARE @tbl AS TABLE
			 (ID INT, WeekDates DATETIME);
			 INSERT INTO @tbl(ID, WeekDates)
				   SELECT Datepart(WEEKDAY, DATEADD(DAY, nbr - 1, @StartDate)),
				   DATEADD(DAY, nbr - 1, @StartDate) AS CurrentWeekDates
				   FROM
				   (
					  SELECT ROW_NUMBER() OVER(ORDER BY c.object_id) AS Nbr
					  FROM sys.columns c
				   ) nbrs
				   WHERE nbr - 1 <= DATEDIFF(DAY, @StartDate, @EndDate);

		IF (NOT EXISTS (
						SELECT 1
						FROM QBTimesheet WITH (NOLOCK)
						WHERE QBTWeekNo = @QBTWeekNo and QBTYear = @QBTYear and [EmploymentMasterID] = @EmploymentMasterID
						)
					)
			BEGIN
				INSERT INTO [dbo].[QBTimesheet]
						   (
						   [EmploymentMasterID]						   
						   ,[ClientID]
						   ,[QBTWeekNo]
						   ,[QBTYear]
						   ,[CreatedBy]
						   ,[CreatedDate]
						   ,IsSubmit
						   )
					 VALUES
						   (
						   @EmploymentMasterID 						  
						   ,@ClientID  
						   ,@QBTWeekNo
						   ,@QBTYear 
						   ,@Userid
						   ,GETDATE()
						   ,@IsSubmit
						   )

				SET @ID = IDENT_CURRENT('QBTimesheet')

				IF @IsSubmit = 1
                    BEGIN
                        INSERT INTO dbo.QBTimesheetPendingTxn
                        (QBTimesheetID,
                        CreatedDate,
                        CompanyID
                        )
                        VALUES
                        (@ID,
                        GETDATE(),
                        1
                        );
                    END;

		IF @IsSendEmail = 1
           BEGIN
			 DECLARE @EmailBodyCandidate VARCHAR(MAX)= NULL;
			 
             DECLARE @EmailSubjects VARCHAR(1000)= NULL;

			 DECLARE @CandidateName VARCHAR(150)= NULL;
			 DECLARE @CandidateID INT= 0;
			 DECLARE @EmailToCan VARCHAR(1000)= NULL;
			 DECLARE @HMName VARCHAR(100) = NULL;
			 

			 Select @EmailBodyCandidate = TemplateFile from TemplateMaster WITH (NOLOCK)
			 WHERE TemplateTitle = 'TimeSheet Fill By Candidate'

			 SET @EmailSubjects = 'Timesheet submitted by #CandidateName#';

			  SELECT @CandidateID = CM.CandidateID, @CandidateName = CM.FirstName+' '+CM.LastName FROM QBTimesheet QBT WITH(NOLOCK)
			 INNER JOIN EmploymentMaster EM WITH(NOLOCK) ON EM.EmploymentMasterID = QBT.EmploymentMasterID
			 INNER JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = EM.CandidateID
			 WHERE QBT.QBTimesheetID = @ID

			 SET @EmailSubjects = REPLACE(@EmailSubjects, '#CandidateName#', ISNULL(@CandidateName, ''));

				SET @EmailToCan = STUFF((SELECT TOP 1 CHM.Email + ';' FROM QBTimesheet QBT WITH(NOLOCK)
							 INNER JOIN EmploymentMaster EM WITH(NOLOCK) ON EM.EmploymentMasterID = QBT.EmploymentMasterID
							 INNER JOIN EmploymentOfferAcceptedTXN EOATxn WITH(NOLOCK) ON EOATxn.EmploymentMasterID = EM.EmploymentMasterID
							 INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.OfferAcceptedTXNID = EOATxn.OfferAcceptedTXNID
				INNER JOIN Multipleselection MS WITH(NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID
				INNER JOIN Selection S WITH(NOLOCK) ON S.SelectionID = MS.SelectionID
				INNER JOIN RequirementhiringmanagerTxn RHT WITH(NOLOCK) ON RHT.RequirementID = S.RequirementID
				INNER JOIN ClientHiringManagerMaster CHM WITH(NOLOCK) ON CHM.ClientHiringManagerID = RHT.ClientHiringManagerID
				WHERE QBT.QBTimesheetID = @ID
				Order by RHT.ClientHiringManagerID DESC
				FOR XML PATH(''), TYPE)
        .value('.','NVARCHAR(MAX)'),1,0,' ') 

		SET @HMName = (SELECT TOP 1 CHM.ClientHiringManagerName FROM QBTimesheet QBT WITH(NOLOCK)
							 INNER JOIN EmploymentMaster EM WITH(NOLOCK) ON EM.EmploymentMasterID = QBT.EmploymentMasterID
							 INNER JOIN EmploymentOfferAcceptedTXN EOATxn WITH(NOLOCK) ON EOATxn.EmploymentMasterID = EM.EmploymentMasterID
							 INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.OfferAcceptedTXNID = EOATxn.OfferAcceptedTXNID
				INNER JOIN Multipleselection MS WITH(NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID
				INNER JOIN Selection S WITH(NOLOCK) ON S.SelectionID = MS.SelectionID
				INNER JOIN RequirementhiringmanagerTxn RHT WITH(NOLOCK) ON RHT.RequirementID = S.RequirementID
				INNER JOIN ClientHiringManagerMaster CHM WITH(NOLOCK) ON CHM.ClientHiringManagerID = RHT.ClientHiringManagerID
				WHERE QBT.QBTimesheetID = @ID
				Order by RHT.ClientHiringManagerID DESC)
			 

			 --Select  @EmailToCan = STUFF((Select CHM.Email + ';' From ClientHiringManagerMaster CHM WITH(NOLOCk)
				--Inner Join FinanceSourceProsClientMapping FSCM WITH(NOLOCK) ON FSCM.ClientID = CHM.ClientID
				--Inner Join FinanceClientMaster FCM WITH(NOLOCK) ON FCM.FinanceClientID = FSCM.FinanceClientID
				--Inner Join QBTimesheet QBT WITH(NOLOCK) ON QBT.ClientID = FCM.FinanceClientID
				--WHERE QBT.QBTimesheetID = @ID
    --     FOR XML PATH(''), TYPE)
    --    .value('.','NVARCHAR(MAX)'),1,2,' ') 

			SET @EmailBodyCandidate = REPLACE(@EmailBodyCandidate, '#ManagerName#', ISNULL(@HMName, ''));
            SET @EmailBodyCandidate = REPLACE(@EmailBodyCandidate, '#daterange#', CAST(@StartDate AS VARCHAR)+' to '+CAST(@EndDate AS VARCHAR));
            SET @EmailBodyCandidate = REPLACE(@EmailBodyCandidate, '#loginurl#', '<a href="'+@LogInUrl+'">'+@LogInUrl+'</a>');
            SET @EmailBodyCandidate = REPLACE(@EmailBodyCandidate, '#CandidateName#', ISNULL(@CandidateName, ''));			
			 
			 IF(@EmailToCan != NULL OR @EmailToCan != '')
				 BEGIN
					 EXEC [dbo].[usp_IU_EmailToCandidate]
							  @FromEmailID = 1,
							  @EmailTo = @EmailToCan,
							  @EmailSubject = @EmailSubjects,
							  @EmailBody = @EmailBodyCandidate,
							  @EmailSentTypeID = 1,
							  @CandidateID = @CandidateID,
							  @RequirementID = NULL,
							  @UserID = 1,
							  @EmailReceiveFromSvcID = NULL,
							  @EmailStatusID = NULL,
							  @IsInstantMail = 0							  
							  --,@ATTACH = null
					END
			END

			END
		ELSE
			BEGIN
				UPDATE [dbo].[QBTimesheet]
					   SET [EmploymentMasterID] = @EmploymentMasterID						 
						  ,[ClientID] = @ClientID
						  ,[ModifiedBy] = @Userid
						  ,[ModifiedDate] = GETDATE()
						  ,IsSubmit = @IsSubmit
					 WHERE  QBTWeekNo = @QBTWeekNo and QBTYear = @QBTYear and [EmploymentMasterID] = @EmploymentMasterID					

					SELECT @ID = QBTimesheetID FROM QBTimesheet WITH (NOLOCK)
						WHERE QBTWeekNo = @QBTWeekNo and QBTYear = @QBTYear and [EmploymentMasterID] = @EmploymentMasterID

					IF @IsApproved <> 1 AND @IsSubmit = 1
                         BEGIN
                             INSERT INTO dbo.QBTimesheetPendingTxn
                             (QBTimesheetID,
                              CreatedDate,
                              CompanyID
                             )
                             VALUES
                             (@ID,
                              GETDATE(),
                              1
                             );
                         END;

					IF @IsApproved = 1
						BEGIN
							EXEC Usp_IU_QBTimesheetApproved 0,@ID,@IsApproved,@Userid
						END

					IF EXISTS(SELECT 1 FROM QBTimesheetRejectTxn WHERE QBTimesheetID = @ID)
                         BEGIN
                             UPDATE QBTimesheetRejectTxn
                               SET IsReject = 0
                             WHERE QBTimesheetID = @ID;
                         END;
		IF @IsSendEmail = 1
           BEGIN
			 --DECLARE @EmailBodyCandidate VARCHAR(MAX)= NULL;
			 
    --         DECLARE @EmailSubjects VARCHAR(1000)= NULL;

			 --DECLARE @CandidateName VARCHAR(150)= NULL;
			 --DECLARE @CandidateID INT= 0;
			 --DECLARE @EmailToCan VARCHAR(1000)= NULL;

			 Select @EmailBodyCandidate = TemplateFile from TemplateMaster WITH (NOLOCK)
			 WHERE TemplateTitle = 'TimeSheet Fill By Candidate'

			 SET @EmailSubjects = 'Timesheet submitted by #CandidateName#';

			  SELECT @CandidateID = CM.CandidateID, @CandidateName = CM.FirstName+' '+CM.LastName FROM QBTimesheet QBT WITH(NOLOCK)
			 INNER JOIN EmploymentMaster EM WITH(NOLOCK) ON EM.EmploymentMasterID = QBT.EmploymentMasterID
			 INNER JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = EM.CandidateID
			 WHERE QBT.QBTimesheetID = @ID

			 SET @EmailSubjects = REPLACE(@EmailSubjects, '#CandidateName#', ISNULL(@CandidateName, ''));
			 
				SET @EmailToCan = STUFF((SELECT TOP 1 CHM.Email + ';' FROM QBTimesheet QBT WITH(NOLOCK)
							 INNER JOIN EmploymentMaster EM WITH(NOLOCK) ON EM.EmploymentMasterID = QBT.EmploymentMasterID
							 INNER JOIN EmploymentOfferAcceptedTXN EOATxn WITH(NOLOCK) ON EOATxn.EmploymentMasterID = EM.EmploymentMasterID
							 INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.OfferAcceptedTXNID = EOATxn.OfferAcceptedTXNID
				INNER JOIN Multipleselection MS WITH(NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID
				INNER JOIN Selection S WITH(NOLOCK) ON S.SelectionID = MS.SelectionID
				INNER JOIN RequirementhiringmanagerTxn RHT WITH(NOLOCK) ON RHT.RequirementID = S.RequirementID
				INNER JOIN ClientHiringManagerMaster CHM WITH(NOLOCK) ON CHM.ClientHiringManagerID = RHT.ClientHiringManagerID
				WHERE QBT.QBTimesheetID = @ID
				Order by RHT.ClientHiringManagerID DESC
				FOR XML PATH(''), TYPE)
        .value('.','NVARCHAR(MAX)'),1,0,' ') 

		SET @HMName = (SELECT TOP 1 CHM.ClientHiringManagerName FROM QBTimesheet QBT WITH(NOLOCK)
							 INNER JOIN EmploymentMaster EM WITH(NOLOCK) ON EM.EmploymentMasterID = QBT.EmploymentMasterID
							 INNER JOIN EmploymentOfferAcceptedTXN EOATxn WITH(NOLOCK) ON EOATxn.EmploymentMasterID = EM.EmploymentMasterID
							 INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.OfferAcceptedTXNID = EOATxn.OfferAcceptedTXNID
				INNER JOIN Multipleselection MS WITH(NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID
				INNER JOIN Selection S WITH(NOLOCK) ON S.SelectionID = MS.SelectionID
				INNER JOIN RequirementhiringmanagerTxn RHT WITH(NOLOCK) ON RHT.RequirementID = S.RequirementID
				INNER JOIN ClientHiringManagerMaster CHM WITH(NOLOCK) ON CHM.ClientHiringManagerID = RHT.ClientHiringManagerID
				WHERE QBT.QBTimesheetID = @ID
				Order by RHT.ClientHiringManagerID DESC)

			 SET @EmailBodyCandidate = REPLACE(@EmailBodyCandidate, '#ManagerName#', ISNULL(@HMName, ''));
            SET @EmailBodyCandidate = REPLACE(@EmailBodyCandidate, '#daterange#', CAST(@StartDate AS VARCHAR)+' to '+CAST(@EndDate AS VARCHAR));
            SET @EmailBodyCandidate = REPLACE(@EmailBodyCandidate, '#loginurl#', '<a href="'+@LogInUrl+'">'+@LogInUrl+'</a>');
            SET @EmailBodyCandidate = REPLACE(@EmailBodyCandidate, '#CandidateName#', ISNULL(@CandidateName, ''));
			 
			 IF(@EmailToCan != NULL OR @EmailToCan != '')
				 BEGIN
					 EXEC [dbo].[usp_IU_EmailToCandidate]
							  @FromEmailID = 1,
							  @EmailTo = @EmailToCan,
							  @EmailSubject = @EmailSubjects,
							  @EmailBody = @EmailBodyCandidate,
							  @EmailSentTypeID = 1,
							  @CandidateID = @CandidateID,
							  @RequirementID = NULL,
							  @UserID = 1,
							  @EmailReceiveFromSvcID = NULL,
							  @EmailStatusID = NULL,
							  @IsInstantMail = 0							  
							  --,@ATTACH = null
					END
			END
			END		

			IF @ID <> 0 AND @ID IS NOT NULL --AND @QBTHoursWorked IS NOT NULL AND @QBTHoursWorked <> '' 
				BEGIN
				--print 'Not Exits'
				
				INSERT INTO [dbo].[QBTimesheetWorkedHours]
								   ([QBTimesheetID]
									,[QBTDated]
									,[QBTHoursWorked]
									,[QBTPayRollTypeID]
									,[QBTNotes]
									,[QBTIsBillable]
									,[IsDeleted]
						   			)
					SELECT @ID, WeekDates, QBHours,QBTPayRollTypeID,QBTNotes,QBTIsBillable,@IsDeleted from @QBTimeSheetTVP tvp
					INNER JOIN @tbl  tb on tb.ID = tvp.ID
					WHERE Not Exists(select 1 from QBTimesheetWorkedHours QB WITH(NOLOCK) where QB. QBTimesheetID = @ID AND  IsDeleted = 0 
									   and tvp.QBTPayRollTypeID  = QB.QBTPayRollTypeID
									   and CAST(TB.WeekDates AS DATE) = CAST(QB.QBTDated AS DATE)
						  )
			--print 'exists'

			UPDATE [dbo].[QBTimesheetWorkedHours]
								SET QBTHoursWorked =   QBHours 
								, QBTNotes = tvp.QBTNotes
								, QBTIsBillable =  tvp.QBTIsBillable
								, IsDeleted = @IsDeleted					
							 FROM QBTimesheetWorkedHours t
									INNER JOIN @tbl  tb on tb.WeekDates = t.QBTDated
									INNER JOIN @QBTimeSheetTVP tvp on tvp.ID=tb.ID																			
							Where t.QBTimesheetID = @ID AND CAST(t.QBTDated as DATE) = cast(tb.WeekDates as date)									
									AND  t.[QBTPayRollTypeID] = tvp.QBTPayRollTypeID
									AND  t.IsDeleted = 0


					--print @ID;

					--IF NOT EXISTS (Select 1 From QBTimesheetWorkedHours t  WITH(NOLOCK)
					--					CROSS JOIN @tbl as d
					--					Where QBTimesheetID = @ID AND CAST(t.QBTDated as DATE) = CAST(Replace(Replace(d.WeekDates,']',''),'[','') as date) AND [QBTPayRollTypeID] = @QBTPayRollTypeID)
					--	BEGIN	
					--		Print  str(@ID) +'insert here' 
										
					--		INSERT INTO [dbo].[QBTimesheetWorkedHours]
					--			   ([QBTimesheetID]
					--				,[QBTDated]
					--				,[QBTHoursWorked]
					--				,[QBTPayRollTypeID]
					--				,[QBTNotes]
					--				,[QBTIsBillable]
					--				,[IsDeleted]
					--	   			)
									
					--		select @ID, WeekDates, QBHours,QBTPayRollTypeID,QBTNotes,QBTIsBillable,@IsDeleted
					--		from @tbl t
					--		inner join @QBTimeSheetTVP tvp on tvp.ID=t.ID
							
									
					--	END
					----ELSE
					----	BEGIN
					----		Print 'update here Else'
					----		--UPDATE [dbo].[QBTimesheetWorkedHours]
					----		--	SET QBTHoursWorked =   Replace(h.Data,':','.') 
					----		--	, QBTNotes = @QBTNotes
					----		--	, QBTIsBillable =  @QBTIsBillable
					----		--	, IsDeleted = @IsDeleted
					----		-- FROM QBTimesheetWorkedHours t
					----		--			CROSS JOIN DBO.Split(@QBTDated,',') as d
					----		--			CROSS JOIN DBO.Split(@QBTHoursWorked,',') as h 
					----		--			Where t.QBTimesheetID = @ID AND CAST(t.QBTDated as DATE) = CAST(Replace(Replace(d.Data,']',''),'[','') as date) AND d.Id = H.Id
					----		--		AND t.QBTimesheetID   =  QBTimesheetID
					----		--		AND  t.[QBTPayRollTypeID] = @QBTPayRollTypeID
					----	END	 
				END
		SELECT @ID
		SET NOCOUNT OFF

	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

