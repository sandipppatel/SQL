
CREATE PROCEDURE [USP_SC_IU_RequirementShiftTimings]

-- =============================================
-- Author:		Sunil Patel
-- Create date: 4th April 2022
-- Description: Insert/update RequirementShiftTimings
-- Parameters	:	Exec [usp_IU_RequirementShiftTimings]  @dtTable
-- Modified to add timezoneid by aravindhan on 26-Apr-2023
-- =============================================
-- Add the parameters for the stored procedure here	
@RequirementID INT = 0,	
@dtTable TT_SC_RequirementShiftTimingsType  READONLY
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;

		DECLARE @RequirementShiftTimingFrom   VARCHAR(8)    = NULL
		DECLARE @RequirementShiftTimingTo     VARCHAR(8)    = NULL
		DECLARE @RequirementHoursPerWeek     NUMERIC(8, 2)  = 0
		DECLARE @RequirementShiftTimingID    INT 
		DECLARE @TimeZoneID    INT 
		

		DECLARE  @min INT = 1  
		DECLARE @max INT
		SELECT @max = COUNT(0) FROM @dtTable

		--Remove RequirementShiftTimings
		DELETE FROM RequirementShiftTimings
                     WHERE RequirementID = @RequirementID
					 AND RequirementShiftTimingID NOT IN (SELECT RequirementShiftTimingID FROM @dtTable)

		While (@min<=@max)
			BEGIN

			SET @RequirementShiftTimingFrom = (SELECT RequirementShiftTimingFrom FROM @dtTable WHERE   ID = @min)
			SET @RequirementShiftTimingTo = (SELECT RequirementShiftTimingTo FROM @dtTable WHERE   ID = @min)
			SET @RequirementHoursPerWeek = (SELECT RequirementHoursPerWeek FROM @dtTable WHERE   ID = @min)		
			SET @RequirementShiftTimingID = (SELECT RequirementShiftTimingID FROM @dtTable WHERE   ID = @min)	
			SET @TimeZoneID = (SELECT TimeZoneID FROM @dtTable WHERE   ID = @min)	

             IF(@RequirementShiftTimingFrom IS NOT NULL
                OR @RequirementShiftTimingFrom <> '')
               AND (@RequirementShiftTimingTo IS NOT NULL
                    OR @RequirementShiftTimingTo <> '')
                 BEGIN
                     IF @RequirementHoursPerWeek IS NULL
                         BEGIN
                             DECLARE @HoursDiff INT= 0;
                             SET @HoursDiff = DATEDIFF(HOUR, CONVERT(DATETIME, @RequirementShiftTimingFrom), CONVERT(DATETIME, @RequirementShiftTimingTo));
                             SET @RequirementHoursPerWeek = @HoursDiff * 5;
                         END;
                     IF NOT EXISTS
                     (
                         SELECT 1
                         FROM RequirementShiftTimings WITH (nolock)
                         WHERE RequirementID = @RequirementID
						 AND RequirementShiftTimingID = @RequirementShiftTimingID 
                     )
                         BEGIN
                             INSERT INTO RequirementShiftTimings
                             (RequirementShiftTimingFrom,
                              RequirementShiftTimingTo,
                              RequirementHoursPerWeek,
                              RequirementID, 
							  FirstTimeZoneId                           
                             )
                             VALUES
                             (@RequirementShiftTimingFrom,
                              @RequirementShiftTimingTo,
                              @RequirementHoursPerWeek,
                              @RequirementID,
							  @TimeZoneID                          
                             );
                         END;
                     ELSE
                         BEGIN
                             UPDATE RequirementShiftTimings
                               SET
                                   RequirementShiftTimingFrom = @RequirementShiftTimingFrom,
                                   RequirementShiftTimingTo = @RequirementShiftTimingTo,
                                   RequirementHoursPerWeek = @RequirementHoursPerWeek,
								   FirstTimeZoneId = @TimeZoneID                                 
                             WHERE RequirementID = @RequirementID 
								AND RequirementShiftTimingID = @RequirementShiftTimingID;
                         END;
                 END;             
				 SET @min=@min+1		
			END
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

