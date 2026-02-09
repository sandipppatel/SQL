


CREATE PROCEDURE [Beta_usp_IU_RequirementPriority] 
/*
	Author			:Haresh 
	Created Date	:01-09-2015
	Description		: Updated the Priority to given a requirement ID
	Parameters		: ---------
*/
@RequirementID INT = NULL
,@Comments VARCHAR(max) = ''
,@CompanyID TINYINT=0
,@UserID INT = 0
AS
BEGIN
  BEGIN TRY

    SET NOCOUNT ON
    IF EXISTS
             (
                 SELECT *
                 FROM RequirementPriorityStartDate WITH (NOLOCK)
                 WHERE RequirementID = @RequirementID AND CompanyID=@CompanyID
             )
                 BEGIN
                     UPDATE RequirementPriorityStartDate
                       SET
                           IsPriority = 0,
                           PriorityDateTo = GETDATE(),
						   ModifiedBy = @UserID,
						   ModifiedDate = GETDATE()
                     WHERE RequirementID = @RequirementID
                           AND PriorityDateTo IS NULL
                           AND IsPriority = 1 ;
                     INSERT INTO RequirementPriorityStartDate
                     (RequirementID,
                      Comments,
                      PriorityDateFrom,
                      PriorityDateTo,
                      IsPriority,
				  CompanyID,
				  CreatedBy,
					CreatedDate
                     )
                     VALUES
                     (@RequirementID,
                      @Comments,
                      GETDATE(),
                      NULL,
                      1,
				  @CompanyID,
				  @UserID,
				  GETDATE()
                     );
                 END;
             ELSE
                 BEGIN
                     INSERT INTO RequirementPriorityStartDate
                     (RequirementID,
                      Comments,
                      PriorityDateFrom,
                      PriorityDateTo,
                      IsPriority,
				  CompanyID,
				  CreatedBy,
					CreatedDate
                     )
                     VALUES
                     (@RequirementID,
                      @Comments,
                      GETDATE(),
                      NULL,
                      1,
				  @CompanyID,
				  @UserID,
				  GETDATE()
                     );
                 END;
   
    SELECT 1 AS SUCCESS

    SET NOCOUNT OFF

  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
	SELECT 0 AS SUCCESS
  END CATCH;
END

GO

