
CREATE PROCEDURE [USP_SC_IU_RequirementMaster]
-- =============================================
-- Author:		Sunil Patel
-- Create date: 18th April 2022
-- Description: Insert/update RequirementMaster
-- Parameters	:	

/*	EXEC	 [dbo].[Usp_SC_IU_RequirementMaster]
			@RequirementID = 28319,
			@RequirementCode = N'RCI-NT-TEST',
			@JobTitleID = 15,
			@JobTypeID = 1,
			@ClientID = 161,
			@CategoryID = 5,
			@PositionsOpened = 4,
			@Slots = 3,
			@RequirementOpenDate = N'2015-10-15 00:00:00.000',
			@RequirementCloseTentativeDate = N'2015-10-31 00:00:00.000',
			@RequirementDuration = N'6 months',
			@RequirementJobDescription = N'<p>NET</p>',
			@ActualRequirement = NULL,
			@IsClientUpdated = 0,
			@IsDeleted = 0,
			@IsRequirementOpenDateASAP = 1
*/

-- Revised History:
--  Name : Sunil Patel
--	Date : 05/05/2022
--	DESC : 1)Change datatype of experience field to resolve issue in posting job 2)Remove slot column

-- =============================================
-- Add the parameters for the stored procedure here		
@RequirementID                 INT          = 0,
@RequirementCode               VARCHAR(150) = NULL,
@ClientJobCode                 VARCHAR(100) = NULL,
@JobTitleID                    INT          = 0,
@JobTypeID                     INT          = 0,
@ClientID                      INT          = 0,
@CategoryID                    INT          = 0,
@PositionsOpened               INT          = 0,
--@Slots                         INT          = 0,
@RequirementOpenDate           DATETIME     = NULL,
@RequirementCloseTentativeDate DATETIME     = NULL,
@RequirementDuration           VARCHAR(120) = NULL,
@RequirementJobDescription     VARCHAR(MAX) = NULL,
--@ActualRequirement             VARCHAR(MAX) = NULL,
--@IsClientUpdated               BIT          = NULL,
@IsDeleted                     BIT          = NULL,
--@IsRequirementOpenDateASAP     BIT          = NULL,
@CreatedOrModifiedBy           INT,
--@SubjectLine                   VARCHAR(255) = NULL,
@DueDate                       DATETIME     = NULL,
@TentativeDate                 DATETIME     = NULL, --Added on 28-July-2020;CAB -3119
--@IsRAR                         BIT          = 0,
--@IsVetsRequirement             BIT          = 0,
@CompanyID                     INT          = 1,
--@IsNeurodiversity              BIT          = 0,
--@ManagedBy                     INT          = 0,
@DepartmentID                  INT          = 0,
--@TimeSheetEntryID              INT          = 0,
@CostCenterNumber              VARCHAR(100) = NULL,
--@IsNationwide				   BIT			= NULL,
--@RecurringFrequency			   INT			= NULL,
@RemoteOptionTypeID			   INT			= NULL,
@StatusID					   INT			= NULL,
@Experience					   VARCHAR(20)	= NULL
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
			 
             DECLARE @Cnt INT= 0, @ID INT;
             DECLARE @isJobTitle BIT= 0, @isJobType BIT= 0, @isClient BIT= 0, @isCategory BIT= 0;
             IF EXISTS
             (
                 SELECT 1
                 FROM JobTitleMaster WTIH(NOLOCK)
                 WHERE JobTitleID = @JobTitleID
             )
                 BEGIN
                     SET @isJobTitle = 1;
                 END;
             IF EXISTS
             (
                 SELECT 1
                 FROM JobTypeMaster WITH (NOLOCK)
                 WHERE JobTypeID = @JobTypeID
             )
                 BEGIN
                     SET @isJobType = 1;
                 END;
             IF EXISTS
             (
                 SELECT 1
                 FROM ClientMaster WITH (NOLOCK)
                 WHERE ClientID = @ClientID
             )
                 BEGIN
                     SET @isClient = 1;
                 END;
             IF EXISTS
             (
                 SELECT 1
                 FROM CategoryMaster WITH (NOLOCK)
                 WHERE CategoryID = @CategoryID
             )
                 BEGIN
                     SET @isCategory = 1;
                 END;			
				 
				 	
             IF @isJobTitle = 1
                AND @isJobType = 1
                AND @isClient = 1
                AND @isCategory = 1
                 BEGIN
                     IF EXISTS
                     (
                         SELECT 1
                         FROM RequirementMaster WITH (nolock)
                         WHERE RequirementID = @RequirementID
                     )
                         BEGIN
                             UPDATE RequirementMaster
                               SET
                                   RequirementCode = @RequirementCode,
                                   ClientJobCode = @ClientJobCode,
                                   JobTitleID = @JobTitleID,
                                   JobTypeID = @JobTypeID,
                                   ClientID = @ClientID,
                                   CategoryID = @CategoryID,
                                   PositionsOpened = @PositionsOpened,
                                   --Slots = @Slots,
                                   RequirementOpenDate = @RequirementOpenDate,
                                   RequirementCloseTentativeDate = @RequirementCloseTentativeDate,
                                   RequirementDuration = @RequirementDuration,
                                   RequirementJobDescription = @RequirementJobDescription,
                                   --ActualRequirement = @ActualRequirement,
                                   --IsClientUpdated = @IsClientUpdated,
                                   IsDeleted = @IsDeleted,
                                   --IsRequirementOpenDateASAP = @IsRequirementOpenDateASAP,
                                   ModifiedBy = @CreatedOrModifiedBy,
                                   ModifiedDate = GETDATE(),
                                   --SubjectLine = @SubjectLine,
                                   DueDate = @DueDate,
                                   --IsRAR = @IsRAR,
                                   --IsVetsRequirement = @IsVetsRequirement,
                                   CompanyID = @CompanyID,
                                   TentativeDate = @TentativeDate,
                                   --IsNeurodiversity = CASE
                                   --                       WHEN @IsNeurodiversity IS NULL
                                   --                       THEN 0
                                   --                       ELSE @IsNeurodiversity
                                   --                   END,
                                   --ManagedBy = CASE
                                   --                WHEN @ManagedBy = 0
                                   --                THEN NULL
                                   --                ELSE @ManagedBy
                                   --            END,
                                   DepartmentID = @DepartmentID,
                                   --TimeSheetEntryID = @TimeSheetEntryID,
                                   CostCenterNumber = @CostCenterNumber,
								   --IsNationwide = @IsNationwide,
								   Experience = @Experience,
								   --RecurringFrequency = CASE
											--				WHEN @StatusID = 16
											--				THEN @RecurringFrequency
											--				ELSE NULL
											--			END,
								   RemoteOptionTypeID = CASE
															WHEN @RemoteOptionTypeID = 0
															THEN NULL
															ELSE @RemoteOptionTypeID
														END									
                             WHERE RequirementID = @RequirementID;
                             SET @ID = @RequirementID;
                         END;
                     ELSE
                         BEGIN
			
                             --RequirementID	RequirementCode	JobTitleID	JobTypeID	ClientID	CategoryID	PositionsOpened	Slots	RequirementOpenDate	RequirementCloseTentativeDate	RequirementDuration	RequirementJobDescription	ActualRequirement	IsClientUpdated	IsDeleted	IsRequirementOpenDateASAP	
                             --		28392	RCI-TEST-004	16	2	1	4	0	2	NULL	NULL	NULL	NULL	NULL	0	0	0	1078	2016-01-04 00:36:49.917	1078	2016-01-04 00:36:49.917
							--BEGIN TRANSACTION;
                             INSERT INTO RequirementMaster
                             (RequirementCode,
                              ClientJobCode,
                              JobTitleID,
                              JobTypeID,
                              ClientID,
                              CategoryID,
                              PositionsOpened,
                              --Slots,
                              RequirementOpenDate,
                              RequirementCloseTentativeDate,
                              RequirementDuration,
                              RequirementJobDescription,
                              --ActualRequirement,
                              --IsClientUpdated,
                              IsDeleted,
                              --IsRequirementOpenDateASAP,
                              CreatedBy,
                              CreatedDate,
                              --SubjectLine,
                              DueDate,
                              --IsRAR,
                              --IsVetsRequirement,
                              CompanyID,
                              TentativeDate,
                              --IsNeurodiversity,
                              --ManagedBy,
                              DepartmentID,
                              --TimeSheetEntryID,
                              CostCenterNumber,
							  --IsNationwide,
							  --RecurringFrequency,
							  RemoteOptionTypeID,
							  Experience 
                             )
                             VALUES
                             (@RequirementCode,
                              @ClientJobCode,
                              @JobTitleID,
                              @JobTypeID,
                              @ClientID,
                              @CategoryID,
                              @PositionsOpened,
                              --@Slots,
                              @RequirementOpenDate,
                              @RequirementCloseTentativeDate,
                              @RequirementDuration,
                              @RequirementJobDescription,
                              --@ActualRequirement,
                              --@IsClientUpdated,
                              @IsDeleted,
                              --@IsRequirementOpenDateASAP,
                              @CreatedOrModifiedBy,
                              GETDATE(),
                              --@SubjectLine,
                              @DueDate,
                             -- @IsRAR,
                              --@IsVetsRequirement,
                              @CompanyID,
                              @TentativeDate,
                              --CASE
                              --    WHEN @IsNeurodiversity IS NULL
                              --    THEN 0
                              --    ELSE @IsNeurodiversity
                              --END,
                              --CASE
                              --    WHEN @ManagedBy = 0
                              --    THEN NULL
                              --    ELSE @ManagedBy
                              --END,
                              @DepartmentID,
                              --@TimeSheetEntryID,
                              @CostCenterNumber,
							  --@IsNationwide,
							  --CASE
								 -- WHEN @StatusID = 16
								 -- THEN @RecurringFrequency
								 -- ELSE NULL
							  --END,
							  CASE
								WHEN @RemoteOptionTypeID = 0
								THEN NULL
								ELSE @RemoteOptionTypeID
							  END,
							  @Experience
                             );
							  --COMMIT TRANSACTION;
                             SELECT @ID = IDENT_CURRENT('RequirementMaster'); 

                             --IF @ClientID in (20,93,94)
                             --IF @ClientID = 197 --only for Dev Srv = ITCS4 197 & ProdSrv ITCS4 201
                             --IF EXISTS
                             --(
                             --    SELECT 1
                             --    FROM ClientMaster WITH (NOLOCK)
                             --    WHERE ClientName LIKE '%DOITT-ITCS4%'
                             --          AND ClientID = @ClientID
                             --) --only for ITCS4
                             --    BEGIN
                             --        EXEC usp_IU_ClientPartnerEmail
                             --             @RequirementID = @ID;
                             --    END;
                         END;
                 END;
             RETURN @ID;
         END TRY
         BEGIN CATCH
			--IF @@TRANCOUNT > 0
			--	ROLLBACK TRANSACTION;
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

