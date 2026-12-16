USE waste_management;

-- TRIGGER 1: VALIDATE RECYCLING RECORD BEFORE INSERT

DROP TRIGGER IF EXISTS trg_recycling_before_insert;

DELIMITER $$

CREATE TRIGGER trg_recycling_before_insert
BEFORE INSERT ON recycling_records
FOR EACH ROW

BEGIN

    DECLARE v_is_recyclable TINYINT DEFAULT NULL;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_is_recyclable = NULL;


    IF NEW.recycled_weight_kg IS NULL
       OR NEW.recycled_weight_kg <= 0 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'Recycled weight must be greater than zero';

    END IF;

    SELECT wc.is_recyclable
    INTO v_is_recyclable

    FROM collection_records col

    INNER JOIN collection_schedules cs
        ON col.schedule_id = cs.schedule_id

    INNER JOIN collection_requests req
        ON cs.request_id = req.request_id

    INNER JOIN waste_categories wc
        ON req.category_id = wc.category_id

    WHERE col.collection_id = NEW.collection_id;


    IF v_is_recyclable IS NULL THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'Invalid collection record or waste category';

    END IF;


    IF v_is_recyclable <> 1 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'Non-recyclable waste cannot be recycled';

    END IF;


    IF NEW.recycling_date > CURRENT_DATE() THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'Recycling date cannot be in the future';

    END IF;

END$$

-- TRIGGER 2: VALIDATE RECYCLING RECORD BEFORE UPDATE

DROP TRIGGER IF EXISTS trg_recycling_before_update;

CREATE TRIGGER trg_recycling_before_update
BEFORE UPDATE ON recycling_records
FOR EACH ROW

BEGIN

    DECLARE v_is_recyclable TINYINT DEFAULT NULL;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_is_recyclable = NULL;


    IF NEW.recycled_weight_kg IS NULL
       OR NEW.recycled_weight_kg <= 0 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'Recycled weight must be greater than zero';

    END IF;


    SELECT wc.is_recyclable
    INTO v_is_recyclable

    FROM collection_records col

    INNER JOIN collection_schedules cs
        ON col.schedule_id = cs.schedule_id

    INNER JOIN collection_requests req
        ON cs.request_id = req.request_id

    INNER JOIN waste_categories wc
        ON req.category_id = wc.category_id

    WHERE col.collection_id = NEW.collection_id;


    IF v_is_recyclable IS NULL THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'Invalid collection record or waste category';

    END IF;


    IF v_is_recyclable <> 1 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'Non-recyclable waste cannot be recycled';

    END IF;

    IF NEW.recycling_date > CURRENT_DATE() THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'Recycling date cannot be in the future';

    END IF;

END$$


DELIMITER ;


-- SECTION 3: VERIFY CREATED TRIGGERS

SHOW TRIGGERS FROM waste_management;

SELECT
    TRIGGER_NAME,
    EVENT_MANIPULATION,
    EVENT_OBJECT_TABLE,
    ACTION_TIMING
FROM information_schema.TRIGGERS
WHERE TRIGGER_SCHEMA = 'waste_management';
