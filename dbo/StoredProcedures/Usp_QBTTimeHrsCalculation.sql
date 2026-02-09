

CREATE PROCEDURE [Usp_QBTTimeHrsCalculation] 

/*
Author		: Sandip Patel
Updated On	: 24/12/2017
Description	: Calculate the weekly regularlly hour and OT hour....
Parameters	: Exec [dbo].[Usp_QBTTimeHrsCalculation] @CLIENTID = 23
*/
--DEclare 
@CLIENTID INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
		   BEGIN TRANSACTION
             IF OBJECT_ID('tempdb..#WeekTimeSheet1') IS NOT NULL
                 BEGIN
                     DROP TABLE #WeekTimeSheet1;
                 END;
             IF OBJECT_ID('tempdb..#TblWeekDay') IS NOT NULL
                 BEGIN
                     DROP TABLE #TblWeekDay;
                 END;
             IF OBJECT_ID('tempdb..#WeekTimeSheet') IS NOT NULL
                 BEGIN
                     DROP TABLE #WeekTimeSheet;
                 END;
             IF OBJECT_ID('tempdb..#MainRecord') IS NOT NULL
                 BEGIN
                     DROP TABLE #MainRecord;
                 END;
				 
              
			SELECT D.ID, D.[DayName] INTO #TblWeekDay
                      FROM DaysPosibleCombination D
                           INNER JOIN FinanceClientMaster C WITH (NOLOCK) ON LTRIM(RTRIM(D.WeekendDay)) = LTRIM(RTRIM(C.WEEKEND))
                                                                     AND C.FinanceClientID = @CLIENTID

			--Select * from #TblWeekDay


             SELECT ROW_NUMBER() OVER(ORDER BY TH.QBTimesheetID ,QBTDated) CNo,
                    B.*,
                    th.QBTDated,
                    th.QBTHoursWorked,
                    TH.QBTimesheetID,
                    TH.QBTimesheetWorkedHoursID,
					IsInvoice
            INTO #WeekTimeSheet
             FROM #TblWeekDay B
                  LEFT JOIN QBTimesheetWorkedHours TH WITH (NOLOCK) ON DATENAME(DW, QBTDATED) = B.DayName
                  INNER JOIN QBTimesheet QB WITH (NOLOCK) ON QB.QBTimesheetID = TH.QBTimesheetID
                  INNER JOIN FinanceClientMaster CM WITH (NOLOCK) ON CM.FinanceClientID = QB.ClientID
             WHERE QB.ClientID = @CLIENTID and TH.IsDeleted = 0 
					AND QB.QBTYear >= 2019
					AND (QB.IsInvoice =0 or QB.IsInvoice is null)
					AND TH.QBTHoursWorked > 0 
					--and qb.QBTimesheetID=39351
             ORDER BY TH.QBTimesheetID ,QBTDated;
			  

			  
			
			select  Min(CNo) Cno,QBTimesheetID,sum(QBTHoursWorked) as TotalHours, ROW_NUMBER() OVER(ORDER BY QBTimesheetID ) SRNo 
			into #MainRecord
			from #WeekTimeSheet
			group by QBTimesheetID
			having sum(QBTHoursWorked)>40


			
			DECLARE @WID INT= 0;
            DECLARE @min INT= 1, @WeekTotalHrs NUMERIC(5, 2)= 0.0, @max int = 0 ;
			SELECT @max = COUNT(1) FROM #MainRecord
            WHILE @min <= @Max
                 BEGIN
				 
						DECLARE @mn INT= 1, @QBDate VARCHAR(4000)= '', @QBTimesheetWorkedHoursID VARCHAR(1000)= '', @QBHr VARCHAR(100)= '', @QBTimeSheetID VARCHAR(1000)= '';
						DECLARE @NewQBTimesheetID INT=0;
						select @NewQBTimesheetID=QBTimesheetID,@WeekTotalHrs=TotalHours from #MainRecord where SRNo=@min
						
						DECLARE @BlHrs NUMERIC(5, 2)= (@WeekTotalHrs - 40.0), @RunningHr NUMERIC(5, 2) = 0.0;


						--select @BlHrs as balance ,@WeekTotalHrs as total
						declare @MinInner int=1,@MaxInner int=0
						
						select @MaxInner =MAX(CNo) ,@MinInner=MIN(cno) from #WeekTimeSheet where QBTimesheetID=@NewQBTimesheetID
						--select @MaxInner as maxi,@MinInner as mini
						while(@MinInner<=@MaxInner)
							begin
								
								DECLARE @Hr NUMERIC(5, 2)= 0.0, @QBTHoursID INT= 0, @RHrs NUMERIC(5, 2)= 0.0, @OTHrs NUMERIC(5, 2)= 0.0, @QBTimeStID int = 0 ;
								Declare @CurHR   NUMERIC(5, 2) = 0.0

								SELECT @RHrs = ts.QBTHoursWorked,
                                @QBTHoursID = ts.QBTimesheetWorkedHoursID,
								@QBTimeStID = ts.QBTimesheetID
                                FROM #WeekTimeSheet ts
								WHERE cno = @MinInner;
								

								
								SET @CurHR=@RHrs
									IF @BlHrs > 0 OR @RHrs < 8
										BEGIN
											--print 'inner if'
											SET @Hr=@RHrs-8;

											 IF @Hr < @BlHrs AND @BlHrs <> 0
													 BEGIN
														IF @RHrs < 8
															BEGIN
																SET @OTHrs = 0;
															END
														ELSE
															 BEGIN
																SET @BlHrs = @BlHrs - @Hr;
																SET @RHrs = 8;
																SET @OTHrs = @Hr;
															 END
													 END;
                                             ELSE
												IF @Hr >= @BlHrs
													 BEGIN
														 SET @RHrs = @RHrs - @BlHrs;
														 SET @OTHrs = @BlHrs;
														 SET @BlHrs = 0;
													END;
										END;

										--update statement
									Declare @CBOT NUMERIC(5, 2) = @OTHrs + @BlHrs
									

									--check week end day saturday and sunday
									IF EXISTS (Select 1 from #WeekTimeSheet Where QBTimeSheetID = @NewQBTimesheetID AND ID in (6,7))
										BEGIN
										  --select (@RunningHr + @RHrs) as running
											IF (@RunningHr + @RHrs) >= 40
												BEGIN
													IF @RunningHr <> 40
														BEGIN	 
															SET @OTHrs = (@RHrs + @OTHrs) - (40 - @RunningHr);
															SET @RHrs = (40 - @RunningHr);
														END
													 ELSE IF @RunningHr = 40
														BEGIN
												     
															SET @OTHrs = (@RHrs + @OTHrs); 
															SET @RHrs = 0;
														END 
													SET @BlHrs = @CBOT - @OTHrs
												END
										END
									
									SET @RunningHr = @RunningHr + @RHrs  
									--Select @RunningHr AS AFTERRunning
                                     IF @OTHrs > 0
                                         BEGIN
								    
                                             UPDATE QBTimesheetWorkedHours
                                               SET	QBTHoursWorked = @RHrs
                                             WHERE QBTimesheetWorkedHoursID = @QBTHoursID;

                                             INSERT INTO QBTimesheetWorkedHours
                                             (QBTimesheetID,
                                              QBTDated,
                                              QBTHoursWorked,
                                              QBTPayRollTypeID,
                                              QBTNotes,
                                              QBTIsBillable,
                                              IsDeleted,
											  ApprovedDate,
											  FinanceTimeSheetStatusID
                                             )
                                                    SELECT QBTimesheetID,
                                                           QBTDated,
                                                           @OTHrs,
                                                           10 QBTPayRollTypeID,
                                                           QBTNotes,
                                                           QBTIsBillable,
                                                           IsDeleted,
														   ApprovedDate,
														   FinanceTimeSheetStatusID
                                                    FROM QBTimesheetWorkedHours
                                                    WHERE QBTimesheetWorkedHoursID = @QBTHoursID
                                                          AND @OTHrs > 0;
                                         END;
								
								SET @MinInner=@MinInner+1
							END

							
				     SET @RunningHr=0.0
					SET @min = @min +1 
					END
           
			  COMMIT TRANSACTION
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
		  IF @@TRANCOUNT > 0  
			BEGIN	
			 ROLLBACK TRANSACTION	 
			END
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

