CREATE PROCEDURE  [Beta_Usp_Career_IU_Selection]
--=============================================
--	Author		: Drashti Patel
--	Created On	: 22nd March 2019
--	Description	: [Beta_Usp_Career_IU_Selection]

/*  Select * from Selection
	Parameters	: EXEC  [dbo].[Beta_Usp_Career_IU_Selection] 1,2,4,21380
*/

--=============================================
@SelectionID   INT = 0,
@CandidateID   INT = 0,
@PriorityID    INT = 0,
@RequirementID INT = 0,
@CompanyID	   INT = 0
AS
     BEGIN
         BEGIN TRY
             ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
             SET NOCOUNT ON;
             DECLARE @ID INT;
             IF(NOT EXISTS
               (
                   SELECT 1
                   FROM [dbo].Selection WITH (NOLOCK)
                   WHERE CandidateID = @CandidateID
                         AND RequirementID = @RequirementID
               ))
                 BEGIN
                     IF(NOT EXISTS
                       (
                           SELECT 1
                           FROM [dbo].Selection WITH (NOLOCK)
                           WHERE SelectionID = @SelectionID
                       ))
                         BEGIN
                             INSERT INTO [dbo].Selection
                             (CandidateID,
                              PriorityID,
                              RequirementID,
                              SelectionDate,
							  CompanyID
                             )
                             VALUES
                             (@CandidateID,
                              @PriorityID,
                              @RequirementID,
                              GETDATE(),
							  @CompanyID
                             );
                             SET @ID = IDENT_CURRENT('Selection');
                         END;
                 END;
             ELSE
                 BEGIN
                     SELECT @SelectionID = SelectionID
                     FROM [dbo].Selection WITH (NOLOCK)
                     WHERE CandidateID = @CandidateID
                           AND RequirementID = @RequirementID;
                     UPDATE [dbo].Selection
                       SET
                           CandidateID = @CandidateID,
                           PriorityID = @PriorityID,
                           RequirementID = @RequirementID,
                           SelectionDate = GETDATE(),
						   CompanyID = @CompanyID
                     WHERE SelectionID = @SelectionID;
                     SET @ID = @SelectionID;
                 END;
             SELECT @ID;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             SELECT-1;
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

